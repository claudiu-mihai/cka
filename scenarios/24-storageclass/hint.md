Indiciu: SC default = adnotarea `storageclass.kubernetes.io/is-default-class: "true"`. Trebuie pusă pe `fast`
**și scoasă/pusă pe "false"** pe `standard`. Cu `WaitForFirstConsumer`, PVC-ul rămâne Pending până apare podul — e normal.
