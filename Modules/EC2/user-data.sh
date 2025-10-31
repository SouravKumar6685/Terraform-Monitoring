#!/bin/bash

# Update system
yum update -y

# Install CloudWatch Agent
yum install -y amazon-cloudwatch-agent

# Create CloudWatch agent configuration
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json << EOF
${cloudwatch_agent_config}
EOF

# Start CloudWatch Agent
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -s -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json

# Install and configure additional monitoring tools
yum install -y stress

# Create custom metrics script
cat > /home/ec2-user/custom_metrics.sh << 'EOS'
#!/bin/bash
while true; do
    # Custom metric example - CPU stress test
    INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
    
    # Push custom metric to CloudWatch
    aws cloudwatch put-metric-data \
        --namespace "Custom/EC2" \
        --metric-name "CustomMetric" \
        --dimensions InstanceId=$INSTANCE_ID \
        --value 1 \
        --unit Count
    
    sleep 60
done
EOS

chmod +x /home/ec2-user/custom_metrics.sh

# Start custom metrics script as background process
nohup /home/ec2-user/custom_metrics.sh > /var/log/custom_metrics.log 2>&1 &

# Create simple web server for health checks
echo "<html><body><h1>${project_name} Instance</h1><p>Instance ID: $(curl -s http://169.254.169.254/latest/meta-data/instance-id)</p></body></html>" > /var/www/html/index.html

python3 -m http.server 80 --directory /var/www/html > /var/www/html/server.log 2>&1 &

echo "User data execution completed"