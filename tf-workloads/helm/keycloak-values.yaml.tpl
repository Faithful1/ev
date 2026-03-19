replicas: 3

image:
  tag: "26.5.5"

# ── Start command ──
command:
  - "/opt/keycloak/bin/kc.sh"
args:
  - "start"
  - "--hostname=${hostname}"
  - "--http-enabled=true"

# ── Service account (Workload Identity) ──
serviceAccount:
  create: false
  name: ${service_account_name}

# ── Database (CloudSQL via Auth Proxy sidecar) ──
database:
  vendor: ${db_vendor}
  hostname: ${db_host}
  port: ${db_port}
  database: ${db_name}
  username: ${db_user}
  password: ${db_password}

# ── Proxy ──
proxy:
  enabled: true
  mode: xforwarded

http:
  relativePath: "/"

# ── CloudSQL Auth Proxy sidecar ──
extraContainers: |
  - name: cloudsql-proxy
    image: gcr.io/cloud-sql-connectors/cloud-sql-proxy:2.21.2
    args:
      - ${cloudsql_connection_name}
      - --private-ip
      - --auto-iam-authn
      - --port=5432
    securityContext:
      runAsNonRoot: true
    resources:
      requests:
        cpu: 100m
        memory: 128Mi
    ports:
      - containerPort: 5432
        name: cloudsql
        protocol: TCP

# ── Ingress with Google-managed cert + static IP ──
ingress:
  enabled: true
  annotations:
    kubernetes.io/ingress.class: "gce"
    kubernetes.io/ingress.global-static-ip-name: ${static_ip_name}
    networking.gke.io/managed-certificates: ${managed_cert_name}
  rules:
    - host: ${hostname}
      paths:
        - path: /
          pathType: Prefix
