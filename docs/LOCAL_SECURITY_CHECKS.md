## поиск секретов;
***Так как все храниться в одном репозитории, пришлось добавить файлы для исключения поиска***
```bash
gitleaks detect --source ../final-project/ --report-format json --report-path ../final-project/security-reports/gitleaks-report-devops.json
```
[Отчет](/security-reports/gitleaks-report-devops.json)

```bash
docker run --rm -v "$PWD/../final-project":/repo trufflesecurity/trufflehog:latest filesystem /repo --json > ../final-project/security-reports/trufflehog-report-devops.json
```
[Отчет](/security-reports/trufflehog-report-devops.json)

## линтинг Dockerfile;
```bash
hadolint ./final-project/Dockerfile -f json > ./final-project/security-reports/hadolink-report-devops.json
```
[Отчет](/security-reports/hadolink-report-devops.json)

## сканирование зависимостей и образов;
***Умышлено оставлены уязвимости***
```bash
trivy image final-project:0.0.1 --format json --timeout 60m --skip-version-check > /security-reports/tryvy-report.json
```
[Отчет](/security-reports/tryvy-report.json)

## SonarQube-анализ;

***Запускаем сборку через мавен.***
```bash
 ~/apache-maven-3.8.6/bin/mvn clean verify sonar:sonar -DskipTests -Dmaven.test.skip=true -Dsonar.projectKey=final-project -Dsonar.host.url=http://localhost:9000 -Dsonar.login=***
```
[Отчет](/security-reports/sonarqube-issue.json)

![img-3-3.png](/img/img-3-3.png)

- dbench
```bash
dbench
```
[Отчет](/security-reports/dbench.log)

![img-3-4.png](/img/img-3-4.png)
