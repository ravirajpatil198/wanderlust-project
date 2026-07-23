#!/bin/bash

# Set the Instance ID and path to the .env file
<<<<<<< HEAD
INSTANCE_ID="i-0c777dbf0211b411d"
=======
INSTANCE_ID="i-0d69962fdf0ee813a"
>>>>>>> 88cb6d8ebbbaf1d6f3cebfdf71de37bd227db053

# Retrieve the public IP address of the specified EC2 instance
ipv4_address=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)

# Path to the .env file
file_to_find="../frontend/.env.docker"

<<<<<<< HEAD
# Check the current VITE_API_PATH in the .env file
current_url=$(cat $file_to_find)

# Update the .env file if the IP address has changed
if [[ "$current_url" != "VITE_API_PATH=\"http://${ipv4_address}:31100\"" ]]; then
    if [ -f $file_to_find ]; then
        sed -i -e "s|VITE_API_PATH.*|VITE_API_PATH=\"http://${ipv4_address}:31100\"|g" $file_to_find
    else
        echo "ERROR: File not found."
    fi
=======
NEW_URL="VITE_API_PATH=\"http://${ipv4_address}:31100\""

# Check if the file exists
if [ -f "$file_to_find" ]; then
    # File exists: update the line using sed
    sed -i -e "s|VITE_API_PATH.*|${NEW_URL}|g" "$file_to_find"
    echo "Updated existing $file_to_find with IP $ipv4_address"
else
    # File does not exist: create it and write the line!
    echo "$NEW_URL" > "$file_to_find"
    echo "Created new $file_to_find with IP $ipv4_address"
>>>>>>> 88cb6d8ebbbaf1d6f3cebfdf71de37bd227db053
fi
