# Architecture

```text
Internet
   |
   | HTTP :80
   v
Public subnet: 10.42.1.0/24
+------------------------------+
| api-gateway EC2              |
| - public IP                  |
| - Nginx reverse proxy        |
| - SSH bastion                |
+------------------------------+
   |
   | private HTTP :3111
   v
Private subnet: 10.42.10.0/24
+------------------------------+        private iii RPC/WebSocket :49134        +------------------------------+
| caller-worker EC2            | <-------------------------------------------- | inference-worker EC2         |
| - iii engine                 |                                               | - Python iii worker          |
| - iii-http                   |                                               | - gemma-3-270m GGUF model    |
| - TypeScript caller worker   |                                               | - no public IP               |
| - no public IP               |                                               +------------------------------+
+------------------------------+
```

Only the `api-gateway` instance receives a public IP. The two worker instances are launched in the private subnet with no public IPs. The private subnet uses a NAT gateway only for outbound package/model downloads.
