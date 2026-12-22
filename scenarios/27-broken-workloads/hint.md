Indiciu: `kubectl -n storefront get pods`. Coloana STATUS îți spune deja categoria problemei
(ImagePullBackOff, CreateContainerConfigError, CrashLoopBackOff, Running dar cu RESTARTS în creștere).
Pentru fiecare pod: `kubectl describe pod` (secțiunea **Events**) și `kubectl logs --previous`.
