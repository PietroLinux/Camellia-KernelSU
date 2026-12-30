# Camellia-KernelSU

Compilação experimental para Xiaomi camellia / camellian (MT6833).

- [Kernel Flyme 4.14.357](https://github.com/camellia-devs/kernel_xiaomi_mt6833/tree/56fa4c938c73d721341bba905790a46259192c60) com camellia_defconfig.
- [KernelSU Next v1.1.1](https://github.com/KernelSU-Next/KernelSU-Next/tree/0d6bdc6364cbfc73517dcfdf7ab23b0ba8045553) integrado ao código com Kprobes. Versão antiga escolhida para teste de compatibilidade com Linux 4.14.
- [Execuções](../../actions/workflows/camellia.yml) disponíveis em Actions. Para recompilar, selecione Run workflow na branch main.

O script confere o modelo, a configuração do driver Novatek NT36672C, o símbolo kernelsu_init e a integridade do arquivo gzip. A presença do driver não garante o funcionamento do touch ou do root.

O artefato de compilação contém Image.gz, config.txt, kernel.release e SHA256SUMS. Extraia o arquivo e rode `sha256sum -c SHA256SUMS` na pasta extraída. **Não instale esse artefato no recovery.** Ele não contém um instalador nem uma imagem de boot. Não grave Image.gz diretamente em boot.

A compatibilidade com crDroid 10.2, os módulos de vendor, o recovery e a inicialização ainda precisa de teste em hardware. Guarde backups fora do aparelho e mantenha uma forma de restaurá-los. Nunca publique imagens de boot pessoais neste repositório.
