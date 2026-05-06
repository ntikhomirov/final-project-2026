# Falco

## Установка
```bash
helm repo add falcosecurity https://falcosecurity.github.io/charts
helm repo update
helm upgrade --install falco falcosecurity/falco -n falco --create-namespace -f k8s/falco-values.yaml
```
## Провекрки:
### Pod
![IMG](/img/img-5-1.png)
### Проверка срабатывания Falco
