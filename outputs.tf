output "search_head_web_url" {
  description = "URL to access Splunk Web UI"
  value       = "http://${aws_instance.splunk_sh.public_ip}:8000"
}

output "indexer_private_ip" {
  description = "Private IP of the Splunk Indexer"
  value       = aws_instance.splunk_indexer.private_ip
}

output "forwarder_public_ip" {
  description = "Public IP of the Universal Forwarder"
  value       = aws_instance.splunk_uf.public_ip
}

