# Ex. 1: primeiro ciclo tfstate no gitignore e drift

## Objetivo
O exercício passa por um ciclo completo de `init` > `plan`> `apply`>`destroy`. Nós declaramos um provider local com versão fixada que cria um recurso `local_file` para escrever "Olá, GAIA MLOps!" em um arquivo txt.
Na primeira parte, o exercício nos convida a analisar o arquivo `tfstate` e o seu conteúdo, a fim de enterdermos sua importância e o motivo de não publicizarmos ele. Na segunda parte do exercício, testamos a edição do arquivo txt fora do Terraform para exemplificar o *drift*.


## Como executar

A partir da raiz do repositório:
```powershell
cd ex1
terraform init      # baixa o provider local na versão registrada no .terraform.lock.hcl
terraform plan      # mostra o que será criado, sem alterar nada
terraform apply     # cria o boas_vindas.txt e grava o terraform.tfstate (confirme com yes)
cat boas_vindas.txt # confere o conteúdo gerado
terraform destroy   # apaga o boas_vindas.txt; o state continua, vazio (confirme com yes)
```

Para reproduzir o *drift*: depois do `apply`, edite diretamente o `boas_vindas.txt` no vscode ou bloco de notas e rode `terraform plan`.

## Respostas

- Abra o arquivo `terraform.tfstate`. O que tem nele? Por que ele não pode ir para o Git?

O arquivo `tfstate` é um JSON que contém o registro do que o Terraform criou e de como cada coisa estava no último `apply`. Ele não pode ir para o Git, pois contém informações sensíveis da nossa infraestrutura em texto puro, por exemplo, tokens de APIs, chaves de certificados TLS/SSL, senhas de banco de dados, regras de firewall..., ou seja, informações que podem servir como porta de entrada, ou fornecer um mapa da nossa infraestrutura a algum possível atacante.
No nosso caso, por exemplo, contém o `sensitive_content` (que está no state como null, mas poderia ser uma senha) que o provider declara como sensível no `sensitive_attributes`, mas só impede de aparecer na tela durante o `plan`, `apply` ou `terraform output`. Além disso, o `tfstate` muda a cada `apply` e versionar não trava para 2 `apply` simultâneos, isso significa que o `tfstate` pode ser sobrescrito se 2 commiters executarem juntos.

- Rode `apply` de novo, edite o arquivo gerado na mão e rode `plan`. O que o Terraform diz? (isso se chama *drift*)

Quando rodamos o primeiro `apply`, o provider cria o documento `boas_vindas.txt` e registra o seu hash SHA-1 no `tfstate`. Quando modificamos o arquivo `boas_vindas.txt` fora do Terraform e executamos o comando `plan` novamente, o Terraform executa um refresh, isso aparece na tela como: `"Refreshing state..."` e o provider encontra no novo arquivo um hash diferente daquele que o último `apply` do recurso `local_file` escreveu no `tfstate`. Então o provider sugere que aquele arquivo não existe mais e o Terraform sugere que há criação nova a aplicar: `(Plan: 1 to add, 0 to change, 0 to destroy` & `# local_file.boas_vindas will be created)`. Ao rodar o `apply` novamente, o provider cria o novo arquivo que sobrescreve o arquivo que foi modificado fora do Terraform -*E  sobrescreve sem aplicar as modificações que fizemos no conteúdo do arquivo*.

- Por que podemos afirmar que o Terraform "sugere que aquele arquivo não existe mais"? 
Porque ao executar modificar o arquivo dentro do Terraform, isto é, editar o conteúdo a ser gerado pelo recurso no `main.tf`, o `terraform plan` também dispara um refresh, mas desta vez o SHA-1 do arquivo `boas_vindas.txt` é igual ao que está registrado pelo ultimo `apply` e, as instruções é que são diferentes. Então ele, ao contrário do *Drift*, sugere que há um arquivo a destruir e um a ser criado: (`Plan: 1 to add, 0 to change, 1 to destroy`). 
Então, através dos dois exemplos de modificação, percebemos que no *drift*, o Terraform não "enxerga" aquele arquivo que modificamos e que, se rodarmos o `apply`, perderemos as modificações que fizemos, pois ao imprimir `1 to add, ..., 0 to destroy` ele está sobrescrevendo/destruindo um arquivo silenciosamente, sem nos avisar. Enquanto a modificação do código `main.tf`, ele identifica e nos informa que irá substituir o arquivo (`# local_file.boas_vindas must be replaced`), e então podemos ter a clareza e certeza de tudo que será adicionado e removido antes de aplicar.

