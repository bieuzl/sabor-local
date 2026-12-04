/// Dados temporários mantidos apenas em memória durante o fluxo de cadastro
/// entre a tela de endereço e a confirmação do código de verificação por e-mail.
/// Nada aqui é gravado no banco nem no armazenamento local antes da validação do OTP.
class DadosCadastroPendente {
  const DadosCadastroPendente({
    required this.nome,
    required this.email,
    required this.cpf,
    required this.celular,
    required this.senha,
    required this.cep,
    required this.rua,
    required this.numero,
    required this.complemento,
    required this.bairro,
    required this.cidade,
    required this.estado,
  });

  final String nome;
  final String email;
  final String cpf;
  final String celular;
  final String senha;
  final String cep;
  final String rua;
  final String numero;
  final String complemento;
  final String bairro;
  final String cidade;
  final String estado;
}
