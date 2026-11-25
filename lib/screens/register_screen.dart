import 'package:flutter/material.dart';
import 'package:idosos/constants/colors.dart';
import 'package:idosos/services/auth_service.dart';
import 'package:idosos/widgets/custom_input.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'goals_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedRole = 'O próprio idoso';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Função de cadastro ligada ao Spring Boot e MariaDB
  void _fazerCadastro() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // Validação dos campos
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, preencha todos os campos.')),
      );
      return;
    }

    if (password.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A senha deve ter pelo menos 8 caracteres.'),
        ),
      );
      return;
    }

    // Diagnóstico
    debugPrint('================================');
    debugPrint('BOTAO CADASTRAR FOI CLICADO');
    debugPrint('Nome: $name');
    debugPrint('Email: $email');
    debugPrint('Perfil: $_selectedRole');
    debugPrint('================================');

    setState(() {
      _isLoading = true;
    });

    bool sucesso = false;

    try {
      debugPrint('INICIANDO REQUISICAO AO AUTH SERVICE');

      sucesso = await AuthService.register(
        name,
        email,
        password,
        'Perfil: $_selectedRole',
      ).timeout(const Duration(seconds: 20));

      debugPrint('RESPOSTA DO CADASTRO: $sucesso');
    } catch (e) {
      debugPrint('ERRO DURANTE O CADASTRO: $e');
    } finally {
      // Garante que o carregamento será encerrado
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }

    if (!mounted) return;

    if (sucesso) {
      debugPrint('CADASTRO REALIZADO COM SUCESSO');

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', email);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => GoalsScreen(userName: name)),
      );
    } else {
      debugPrint('CADASTRO FALHOU');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Erro ao criar conta. Verifique a conexão ou se o e-mail já está cadastrado.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/logo_reage.png',
                      width: 55,
                      height: 55,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'ReAge',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                        fontFamily: 'Times New Roman',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              const Text(
                'Comece a se cuidar',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                  fontFamily: 'Times New Roman',
                ),
              ),
              const SizedBox(height: 8),

              const Text(
                'Crie uma conta para montar seu plano pessoal.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                  fontFamily: 'Times New Roman',
                ),
              ),
              const SizedBox(height: 24),

              CustomInput(
                controller: _nameController,
                label: 'Como quer ser chamado?',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 16),

              CustomInput(
                controller: _emailController,
                label: 'E-mail',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              CustomInput(
                controller: _passwordController,
                label: 'Senha (mínimo de 8 caracteres)',
                icon: Icons.lock_outline,
                isPassword: true,
              ),
              const SizedBox(height: 16),

              const Text(
                'Quem está cadastrando?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                  fontFamily: 'Times New Roman',
                ),
              ),
              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFFB703),
                    width: 1.5,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedRole,
                    isExpanded: true,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textDark,
                      fontFamily: 'Times New Roman',
                    ),
                    items:
                        <String>[
                          'O próprio idoso',
                          'Familiar / Cuidador',
                          'Profissional de saúde',
                        ].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedRole = newValue!;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB703),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  onPressed: _isLoading ? null : _fazerCadastro,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text(
                          'Criar conta',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            fontFamily: 'Times New Roman',
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),

              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Já tem uma conta? ',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 15,
                        fontFamily: 'Times New Roman',
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Text(
                        'Entrar',
                        style: TextStyle(
                          color: Color(0xFFFFB703),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          fontFamily: 'Times New Roman',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
