abstract class Climate {
  /// Ativado quando o player entra na zona
  void start();

  /// Atualizado enquanto o efeito estiver ativo
  void update(double dt);

  /// Interação manual (se existir)
  void onTap();

  /// Chamado ao sair da zona
  void stop();
}
