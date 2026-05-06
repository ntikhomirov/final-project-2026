## 1. Секреты

Лучше хранить отдельно.

### [`k8s/app-secret.yaml`](/k8s/app-secret.yaml)

Для production лучше не коммитить такой файл в открытом виде, а создавать секрет через CI/CD или Sealed Secrets / External Secrets.

## 2. PostgreSQL Service

### [`k8s/postgres-service.yaml`](/k8s/postgres-service.yaml)


## 3. PostgreSQL StatefulSet

### [`k8s/postgres-statefulset.yaml`](/k8s/postgres-statefulset.yaml)


## 4. PetClinic Service

### [`k8s/service.yaml`](/k8s/service.yaml)

## 5. PetClinic Deployment

Тут важно:
- образ из Harbor указывать **по digest**;
- использовать `imagePullSecrets`;
- запускать контейнер с жёстким `securityContext`;
- смонтировать `emptyDir` в `/tmp`, потому что при `readOnlyRootFilesystem: true` Java-приложению часто нужен временный каталог.

### [`k8s/deployment.yaml`](/k8s/deployment.yaml)

## 6. Ingress

***Делаем самоподписной сертификат:***
```bash
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls.key \
  -out tls.crt \
  -subj "/CN=petclinic.local/O=petclinic.local"
```

***Cоздаем секрет для ingress:***
```bash
kubectl create secret tls petclinic-tls \
  --cert=tls.crt \
  --key=tls.key \
  -n app
```    

### [`k8s/ingress.yaml`](/k8s/ingress.yaml)

***Пришлось поплакать - отсутствует сам ingress***
```bash
helm install ingress-nginx ingress-nginx/ingress-nginx --namespace ingress-nginx --create-namespace --set controller.hostNetwork=true --set controller.daemonset.useHostPort=true --set controller.kind=DaemonSet --set controller.service.type=ClusterIP
```

## 7. Секрет для Harbor

Если образ лежит в приватном Harbor, кластеру нужен `docker-registry` secret.

Пример команды:

```bash
kubectl create secret docker-registry harbor-registry-secret \
  --docker-server=harbor.devsecops.education-services.ru \
  --docker-username="$HARBOR_USERNAME" \
  --docker-password="$HARBOR_PASSWORD" \
  --docker-email="devnull@yandex"
```

---

## 8. Применение манифестов

```bash
kubactl create ns app
kubectl apply -f k8s/app-secret.yaml -n app
kubectl apply -f k8s/postgres-service.yaml -n app
kubectl apply -f k8s/postgres-statefulset.yaml -n app
kubectl apply -f k8s/service.yaml -n app
kubectl apply -f k8s/deployment.yaml -n app
kubectl apply -f k8s/ingress.yaml -n app
```

---

## 9. Проверка

### Проверить ресурсы

```bash
kubectl get pods -n app
kubectl get svc -n app
kubectl get ingress -n app
```
![IMG](/img/img-4-1.png)

### Проверить логи приложения

```bash
kubectl logs deploy/petclinic -n app
```
![IMG](/img/img-4-2.png)

### Проверить Ingress

Временно добавить запись в `/etc/hosts`:

```text
<INGRESS_IP> petclinic.local
```

После этого открыть:

```text
https://petclinic.local
```

![IMG](/img/img-4-3.png)

## 10. Учтено

### По security requirements
В примере соблюдены требования:
- `runAsNonRoot: true`
- `readOnlyRootFilesystem: true`
- `allowPrivilegeEscalation: false`
- `capabilities.drop: ["ALL"]`
- секреты вынесены в `Secret`
- образ приложения указывается по `digest`
