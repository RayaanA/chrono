import json
import boto3
from sentence_transformers import SentenceTransformer
from pinecone import Pinecone

# Initialize global resources
pc = Pinecone(api_key="pcsk_52F1tL_MnZUUVQEJTYPWEoQVkvdAA43kNKbCkbNKFQmmmXp6TovPpV8NwsFbJotkgNZ8sP")
model = SentenceTransformer('/model')  # Ensure model is included in your Lambda package
index = pc.Index("embeddingdb")  # Pinecone index initialization
dynamodb = boto3.client('dynamodb', region_name='us-east-1')

# DynamoDB table names
POST_TABLE = 'Post-wxv5v5y5rfgxtec5xcgqp6hjhu-dev'
FEED_TABLE = 'feed-wxv5v5y5rfgxtec5xcgqp6hjhu-dev'

def handler(event, context):
    print('Received event:', json.dumps(event, indent=2))

    try:
        # Extract the single record from the event
        record = event['Records'][0]

        # Process INSERT events only
        if record['eventName'] != 'INSERT':
            print("Skipping non-INSERT event.")
            return {'statusCode': 200, 'body': 'Event skipped'}

        # Extract necessary fields from DynamoDB NewImage
        new_image = record['dynamodb'].get('NewImage', {})
        post_id = new_image.get('id', {}).get('S')
        action = new_image.get('action', {}).get('S')
        caption = new_image.get('caption', {}).get('S', '')
        location = new_image.get('location', {}).get('S', '')
        owner = new_image.get('owner', {}).get('S', '')

        if not post_id or not action:
            print("Missing required fields: 'id' or 'action'.")
            return {'statusCode': 400, 'body': 'Missing required fields'}

        print(f"Processing post: {post_id}")

        # Generate embedding for the action
        embedding = model.encode(action).tolist()

        # Store embedding in Pinecone
        index.upsert([
            {
                "id": post_id,
                "values": embedding,
                "metadata": {
                    "caption": caption,
                    "owner": owner,
                    "location": location
                }
            }
        ])

        # Query Pinecone for similar posts
        query_response = index.query(
            vector=embedding,
            top_k=10,  # Adjust top_k based on desired number of matches
            include_metadata=True
        )

        # Prepare similar posts data
        similar_posts = [
            {
                "id": match["id"],
                "similarity": match["score"],
                "caption": match["metadata"]["caption"],
                "location": match["metadata"]["location"],
                "owner": match["metadata"]["owner"],
            }
            for match in query_response["matches"]
        ]

        # Update the user's feed in DynamoDB
        dynamodb.put_item(
            TableName=FEED_TABLE,
            Item={
                'id': {'S': owner},  # Use owner as the primary key
                'check': {'BOOL': True},
                'similarities': {'L': [
                    {
                        'M': {
                            'id': {'S': similar['id']},
                            'similarity': {'N': str(similar['similarity'])},
                            'caption': {'S': similar['caption']},
                            'location': {'S': similar['location']},
                            'owner': {'S': similar['owner']}
                        }
                    }
                    for similar in similar_posts
                ]}
            }
        )

        print(f"Successfully processed post {post_id}")
        return {'statusCode': 200, 'body': 'Post processed successfully'}

    except Exception as e:
        print(f"Error processing event: {str(e)}")
        return {'statusCode': 500, 'body': f"Error: {str(e)}"}
