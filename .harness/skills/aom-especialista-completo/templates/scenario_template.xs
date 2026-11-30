// ============================================================
// Template de Cenário / Campanha — Age of Mythology
// Use este esqueleto para criar cenários customizados.
// Salve como .xs e carregue no Trigger Editor do jogo.
// ============================================================

// ---- Variáveis de quest (persistem entre triggers) ----
// qv_wave, qv_timer, qv_objective_complete, etc.

// ============================================================
// FUNÇÕES AUXILIARES
// ============================================================

// Inicializa variáveis de quest no início do cenário
void initScenario()
{
  trQuestVarSet("qv_wave", 0);
  trQuestVarSet("qv_timer", 0);
  trQuestVarSet("qv_objectives_complete", 0);
  trEchoInfo("Cenário inicializado");
}

// Cria um objetivo no painel do jogador
int createObjective(string name, string description, int type = 0)
{
  // type: 0 = Primary, 1 = Secondary, 2 = Hidden
  int objID = trCreateObjective(name, description, type);
  trEchoInfo("Objetivo criado: " + name);
  return objID;
}

// ============================================================
// TRIGGERS (chamados pelo editor de triggers do jogo)
// ============================================================

// Trigger: Setup Inicial (Condition: Always, tempo 0)
void triggerSetup()
{
  initScenario();
  createObjective("Defender Wonder", "Proteja o Wonder por 20 minutos", 0);
  createObjective("Sobreviver às Waves", "Resista a 10 waves de inimigos", 1);
  trLetterBox(true);
  trFadeIn(0, 0, 0, 2.0);
  trEchoInfo("Setup concluído");
}

// Trigger: Vitória por Tempo (Condition: Timer 1200s = 20 min)
void triggerVictoryTime()
{
  int objDefend = trCreateObjective("Defender Wonder", "temp", 0);
  trSetObjectiveComplete(objDefend, true);
  trPlayerVictory(1);
  trEchoInfo("Vitória por tempo!");
}

// Trigger: Derrota se Wonder destruído (Condition: Units in Area, Wonder count <= 0)
void triggerDefeatWonder()
{
  trPlayerDefeat(1);
  trEchoInfo("Wonder destruído - Derrota!");
}

// Trigger: Wave de Inimigos (Condition: Timer a cada 120s)
void triggerWave()
{
  int wave = xsRound(trQuestVarGet("qv_wave"));
  wave = wave + 1;
  trQuestVarSet("qv_wave", wave);
  
  trEchoInfo("Wave " + wave + " iniciada");
  
  // Spawna inimigos
  for (int i = 0; i < 5 + wave; i++)
  {
    trUnitCreate("Hoplite", 2, vector(200, 0, 200), 0);
  }
  
  // Se chegou na wave 10, dá bônus
  if (wave >= 10)
  {
    trQuestVarSet("qv_objectives_complete", 1);
    int objSurvive = trCreateObjective("Sobreviver às Waves", "temp", 1);
    trSetObjectiveComplete(objSurvive, true);
  }
}

// Trigger: Cinemática de Introdução
void triggerIntroCinematic()
{
  trLetterBox(true);
  trPlayMovie("introCG.avi");
  trChatSendSpoofed(99, "Há muito tempo, os deuses caminhavam entre os mortais...");
  trCameraCut(vector(50, 0, 50), 45, 0, 30);
  trCameraPan(vector(50, 0, 50), vector(100, 0, 100), 10.0, 45, 0, 30);
  trChatSendSpoofed(99, "Agora, o destino está em suas mãos.");
  trFadeOut(0, 0, 0, 2.0);
  trLetterBox(false);
  
  // Habilita trigger de gameplay
  trEnableTrigger("Gameplay_Start");
}

// ============================================================
// EXEMPLO DE USO EM TRIGGER EDITOR (XML)
// ============================================================
// Veja templates/trigger_template.xml para o formato XML completo.
// Mapeamento:
//   triggerSetup        → Condition: Always → Effect: comando XS acima
//   triggerVictoryTime  → Condition: Timer 1200 → Effect: trPlayerVictory
//   triggerDefeatWonder → Condition: Units in Area (Wonder <= 0) → Effect: trPlayerDefeat
//   triggerWave         → Condition: Timer 120 (loop) → Effect: comando XS wave
//   triggerIntroCinematic → Condition: Timer 0 → Effect: cinemática
