# Service does not route traffic
> Domain: Troubleshooting · Weight: 5% · ~6 min

In namespace `blog`, the service `frontend-svc` should expose the pods of deployment `frontend`
on port 80, but requests to `http://frontend-svc.blog` time out or are refused.

1. Fix it so that `http://frontend-svc.blog:80` returns the nginx welcome page from inside the cluster.
2. Do not modify or recreate the deployment `frontend`. Keep the service name `frontend-svc`.
