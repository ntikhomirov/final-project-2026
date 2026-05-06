# Falco

[falco-values.yaml](/k8s/falco-values.yaml)

[falco-rules.yaml](/k8s/falco-rules.yaml)

## Установка
```bash
helm repo add falcosecurity https://falcosecurity.github.io/charts
helm repo update
helm upgrade --install falco falcosecurity/falco -n falco --create-namespace -f k8s/falco-values.yaml
```
## Провекрки:
### Pod
![IMG](/img/img-5-1.png)
### Проверка срабатывания Falco на чтение файла /etc/passwd

```bash
kubectl exec -n app postgres-0 -- sh -c "cat /etc/passwd"
kubectl logs -n falco -l app.kubernetes.io/name=falco --tail=100
```

Видим события в логе:

![IMG](/img/img-5-2.png)

# Kyverno
