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
[kyverno-policy.yaml](/k8s/kyverno-policy.yaml)
## Установка
```bash
helm repo add kyverno https://kyverno.github.io/kyverno/
helm repo update
helm upgrade --install kyverno kyverno/kyverno -n kyverno --create-namespace
kubectl apply -f k8s/kyverno-policy.yaml
```

Проверка:
```bash
kubectl run bad-pod --image=nginx
```

![IMG](/img/img-5-3.png)


# ZAP
[zap-job.yaml](k8s/zap-job.yaml)
## Установка ZAP
```bash
kubectl apply -f ./k8s/zap-job.yaml
```

![IMG](/img/img-5-4.png)

[Отчет - JSON](/security-reports/zap-report.json)

[Отчет - HTML](/security-reports/zap-report.json)

# kube-bench
[kube-bench-job.yaml](/k8s/kube-bench-job.yaml)
## Установка Kube-bench
```bash
kubectl apply -f k8s/kube-bench-job.yaml
```

[LOGS](/security-reports/kube-bench.txt)
