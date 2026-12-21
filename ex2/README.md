# Ex. 2: variáveis tipadas

## Objetivo

Criar a variável `ambiente`, do tipo `string`, com uma validação que só aceita `dev` ou `prod`, e usá-la no nome e no conteúdo do arquivo gerado. Os valores de cada ambiente ficam em `dev.tfvars` e `prod.tfvars`. O exercício também testa um valor inválido (`qa`) e como o Terraform trata os tipos.

## Como executar

A partir da raiz do repositório:

```powershell
cd ex2
terraform init
terraform plan -var-file="dev.tfvars"     # mostra a criação do ambiente_dev.txt
terraform apply -var-file="dev.tfvars"    # cria o ambiente_dev.txt (confirme com yes)
terraform apply -var-file="prod.tfvars"   # troca para o ambiente_prod.txt: uma pasta, um state, um ambiente por vez
terraform plan -var="ambiente=qa"         # tem que falhar na validação
terraform destroy -var-file="dev.tfvars"  # apaga o arquivo; o destroy também precisa de um valor válido (confirme com yes)
```

No PowerShell, as aspas em `-var-file="..."` e `-var="..."` são obrigatórias: sem elas, o PowerShell quebra o argumento no ponto e o Terraform recebe `-var-file=dev`.

## Respostas

- Responda: HCL é fortemente tipado?

O HCL não é uma linguagem fortemente tipada, porque ao realizar os testes, percebi que quando declaramos o `type = string` e declaramos `ambiente = true` (booleano), o `plan` só recusou por causa da nossa validação de "dev" ou "prod":

```text
│ O ambiente deve ser dev ou prod.
│
│ This was checked by the validation rule at variables.tf:5,3-13.
```

e não por ser um valor booleano `true`, ele simplemente converteu em string e aceitou o tipo como se o fosse: `var.ambiente is "true"`

Já quando colocamos, por exemplo, `ambiente = ["dev", "prod"]`, o Terraform não aceita e nega por ser uma `tupla`, tipo diferente do `string` que declaramos:

```text
Error: Invalid value for input variable

The given value is not suitable for var.ambiente declared at
variables.tf:1,1-20: string required, but have tuple.
```

Ou seja, o Terraform não é fortemente tipado (aceitou booleano como texto), mas ele verifica sim o tipo que foi declarado (como no exemplo da lista).

- O que acontece se você não colocar `type`?

Sem o `type`, o terraform aceita qualquer tipo como um valor válido. Mas, isso não significa que está tudo correto e nos conformes, pelo contrário, isso acometeria um problema "silencioso" se o nosso bloco `validation` não existisse e não bloqueasse aquilo que for diferente de "dev" ou "prod" para o valor de `ambiente`.

Nos testes, comentei a linha que especificava o tipo, o Terraform passou a aceitar uma lista `["dev", "prod"]` como valor, ou seja, não apontou problema como `string required, ...tuple`, mas só não passou por causa do nosso bloco de validação em que exige "dev" ou "prod".

Em um segundo teste, comentei o bloco de validação e o `type`, ao rodar o `plan`, o Terraform identificou problema no arquivo `main.tf` (longe de onde está o erro real). Ou seja, sem especificar o `type`, se não tivermos o bloco de validação, o Terraform perde a capacidade de enxergar onde está o erro real.

**Pode parecer que o bloco de validação na verdade é que é o importante, mas nesse exemplo, ele só identificou o erro por coincidência, por ela comparar utilizando `==`, se a validação fosse outra, teria passado e só daria problema no `main.tf`. Por isso o `type` é que é importante nesse caso e foi ele quem nos fez falta.**
