import json
import boto3
import os
from sentence_transformers import SentenceTransformer
from pinecone import Pinecone

# Initialize global resources (loaded once per container, survives warm starts)
pc = Pinecone(api_key=os.environ.get('PINECONE_API_KEY', 'pcsk_52F1tL_MnZUUVQEJTYPWEoQVkvdAA43kNKbCkbNKFQmmmXp6TovPpV8NwsFbJotkgNZ8sP'))
model = SentenceTransformer('/model')
index = pc.Index("embeddingdb")
dynamodb = boto3.client('dynamodb', region_name='us-east-1')

# DynamoDB table names
POST_TABLE = os.environ.get('POST_TABLE', 'Post-wxv5v5y5rfgxtec5xcgqp6hjhu-dev')
FEED_TABLE = os.environ.get('FEED_TABLE', 'feed-wxv5v5y5rfgxtec5xcgqp6hjhu-dev')

def handler(event, context):
    print('Received event:', json.dumps(event, indent=2))

    try:
        # Process all records in the batch
        for record in event.get('Records', []):
            process_record(record)

        return {'statusCode': 200, 'body': 'Batch processed successfully'}

    except Exception as e:
        print(f"Error processing event: {str(e)}")
        return {'statusCode': 500, 'body': f"Error: {str(e)}"}


def process_record(record):
    """Process a single DynamoDB stream record."""

    # Process INSERT events only
    if record['eventName'] != 'INSERT':
        print("Skipping non-INSERT event.")
        return

    # Extract necessary fields from DynamoDB NewImage
    new_image = record['dynamodb'].get('NewImage', {})
    post_id = new_image.get('id', {}).get('S')
    action = new_image.get('action', {}).get('S', '')
    caption = new_image.get('caption', {}).get('S', '')
    location = new_image.get('location', {}).get('S', '')
    owner = new_image.get('owner', {}).get('S', '')
    created_at = new_image.get('createdAt', {}).get('S', '')

    if not post_id or not action:
        print("Missing required fields: 'id' or 'action'.")
        return

    print(f"Processing post: {post_id} by {owner}")

    # Generate embedding using action + caption for richer similarity
    # This creates better matches based on both activity type and context
    text_to_embed = f"{action} {caption}".strip()
    embedding = model.encode(text_to_embed).tolist()

    # Store embedding in Pinecone with metadata
    index.upsert([
        {
            "id": post_id,
            "values": embedding,
            "metadata": {
                "action": action,
                "caption": caption,
                "owner": owner,
                "location": location,
                "createdAt": created_at
            }
        }
    ])

    # Query Pinecone for similar posts (get more to filter)
    query_response = index.query(
        vector=embedding,
        top_k=50,  # Get more results to filter
        include_metadata=True,
        filter={
            "owner": {"$ne": owner}  # Exclude user's own posts from their feed
        }
    )

    # Prepare similar posts data (limit to top 20 after filtering)
    similar_posts = []
    for match in query_response.get("matches", [])[:20]:
        metadata = match.get("metadata", {})
        similar_posts.append({
            "id": match["id"],
            "similarity": match["score"],
            "caption": metadata.get("caption", ""),
            "location": metadata.get("location", ""),
            "owner": metadata.get("owner", ""),
            "action": metadata.get("action", "")
        })

    # Update the user's feed in DynamoDB
    # Include __typename for Amplify GraphQL compatibility
    dynamodb.put_item(
        TableName=FEED_TABLE,
        Item={
            'id': {'S': owner},
            '__typename': {'S': 'feed'},
            'check': {'BOOL': True},
            'postID': {'S': post_id},  # Track which post triggered this feed update
            'similarities': {'L': [
                {
                    'M': {
                        'id': {'S': similar['id']},
                        'similarity': {'N': str(similar['similarity'])},
                        'caption': {'S': similar['caption']},
                        'location': {'S': similar['location']},
                        'owner': {'S': similar['owner']},
                        'action': {'S': similar.get('action', '')}
                    }
                }
                for similar in similar_posts
            ]},
            'updatedAt': {'S': created_at or ''},
            'createdAt': {'S': created_at or ''}
        }
    )

    print(f"Successfully processed post {post_id}, found {len(similar_posts)} similar posts")
