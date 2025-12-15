import json
import boto3
from sentence_transformers import util

# Initialize DynamoDB client
dynamodb = boto3.client('dynamodb', region_name='us-east-1')

def handler(event, context):
    """
    AWS Lambda function to process new or updated posts and find similar posts.
    """
    print('Received event:', json.dumps(event, indent=2))
    # Ensure the event has records
    if 'Records' not in event or not event['Records']:
        error_message = "Event payload missing 'Records'."
        print(error_message)
        return {
            'statusCode': 400,
            'body': json.dumps({'error': error_message})
        }

    results = []
    for record in event.get('Records', []):
        try:
            # Process INSERT or MODIFY events only
            if record['eventName'] != 'MODIFY':
                print(f"Skipping event {record['eventID']} as it is not MODIFY.")
                continue

            # Extract post_id and embedding from the event
            new_image = record['dynamodb'].get('NewImage', {})
            post_id = new_image.get('id', {}).get('S')
            owner = new_image.get('owner', {}).get('S')
            embedding = [float(val['N']) for val in new_image.get('embedding', {}).get('L', [])]

            # Validate presence of post_id and embedding
            if not post_id or not embedding:
                print(f"Skipping record {record['eventID']} due to missing 'id' or 'embedding'.")
                continue

            print(f"Processing record {record['eventID']} with id: {post_id}")

            """
                        # Validate presence of owner and embedding
            if not owner or not embedding:
                print(f"Skipping record {record['eventID']} due to missing 'owner' or 'embedding'.")
                continue

            print(f"Processing record {record['eventID']} for owner: {owner}")"""

            # Retrieve all posts from the database
            response = dynamodb.scan(TableName='Post-wxv5v5y5rfgxtec5xcgqp6hjhu-dev')
            posts = response.get('Items', [])
            
            # Compute similarities for all posts
            scores = [
                {
                    'id': post['id']['S'],
                    'similarity': compute_similarity(embedding, [float(x['N']) for x in post['embedding']['L']]),
                    'caption':post['caption']['S'],
                    'link' : post['link']['S'],
                    'location' : post['location']['S'],
                    'owner' : post['owner']['S']
                 }
                for post in posts if 'embedding' in post and post['id']['S'] != post_id
                ##for post in posts if 'embedding' in post and post['owner']['S'] != owner
            ]

            # Sort posts by similarity in descending order
            sorted_posts = sorted(scores, key=lambda x: x['similarity'], reverse=True)

            print(f"Similar posts for id {post_id}: {sorted_posts}")

            # Update or create the owner's record in the Feed table
            dynamodb.put_item(
                TableName='feed-wxv5v5y5rfgxtec5xcgqp6hjhu-dev',
                Item={
                    'id': {'S': owner},  # Use owner as the primary key
                    'owner': {'S': owner},
                    'check': {'BOOL': True},
                    'similarities': {'L': [
                        {
                            'M': {
                                'id': {'S': similar['id']},
                                'similarity': {'N': str(similar['similarity'])},
                                'caption': {'S': similar['caption']},
                                'link': {'S': similar['link']},
                                'location': {'S': similar['location']},
                                'owner': {'S': similar['owner']}
                            }
                        }
                        for similar in sorted_posts
                    ]}
                }
            )
            # Append result for this record
            results.append({
                'post_id': post_id,
                'status': 'success',
                'similar_posts': sorted_posts
            })

        except Exception as e:
            error_message = f"Error processing record {record.get('eventID', 'unknown')}: {str(e)}"
            print(error_message)
            results.append({
                'post_id': record.get('dynamodb', {}).get('NewImage', {}).get('id', {}).get('S', 'Unknown'),
                'status': 'error',
                'error': error_message
            })

    return {
        'statusCode': 200,
        'body': json.dumps(results)
    }


def compute_similarity(user_embedding, post_embedding):
    """
    Computes the similarity score between the user embedding and another post embedding.
    """
    return util.pytorch_cos_sim(user_embedding, post_embedding).item()
"""
def format_item(item):

   # Formats a dictionary item to DynamoDB format.

    return {
        'id': {'S': item['id']},
        'similarity': {'N': str(item['similarity'])},
        'caption': {'S': item['caption']},
        'link': {'S': item['link']},
        'location': {'S': item['location']},
        'owner': {'S': item['owner']}
    }

"""
