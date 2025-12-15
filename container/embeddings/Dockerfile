FROM public.ecr.aws/lambda/python:3.13

# Copy requirements.txt to the container
COPY requirements.txt /tmp/

# Install Python dependencies
RUN pip install --upgrade pip && \
    pip install -r /tmp/requirements.txt

# Preload the Hugging Face model into a directory
RUN python -c "from sentence_transformers import SentenceTransformer; SentenceTransformer('all-MiniLM-L6-v2').save('/model')"

# Copy your application code
COPY index.py /var/task/index.py

# Set the CMD for the AWS Lambda runtime
CMD ["index.handler"]
