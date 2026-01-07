Garage S3-compatible storage deployed successfully.

Next steps:
  1. Check cluster status: nomad alloc exec <alloc-id> garage status
  2. Assign node capacity: garage layout assign -z dc1 -c 10G <node-id>
  3. Apply layout: garage layout apply --version 1
  4. Create bucket: garage bucket create my-bucket
  5. Create key: garage key create my-key

Documentation: https://garagehq.deuxfleurs.fr/documentation/
