#!/bin/bash
yum update -y
yum install -y amazon-ssm-agent httpd
systemctl enable amazon-ssm-agent httpd
systemctl start amazon-ssm-agent httpd
echo "Hey here's the server" > /var/www/html/index.html