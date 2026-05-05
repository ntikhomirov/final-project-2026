# final project
# SECURITY_DESIGN

## Схема развёртывания

Ниже приведена упрощённая схема развёртывания приложения с компонентами Ingress, Web и DB.
```mermaid
flowchart TD
    U[User / Client] --&gt; I[Ingress / Reverse Proxy]
    I --&gt; W[Web Application]
    W --&gt; D[(Database)]

    A[Admin / Developer] --&gt; I
    W --&gt; L[Logs / Monitoring]
    I --&gt; L
