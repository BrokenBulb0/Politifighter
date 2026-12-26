# Arquitectura
Godot 4.x: scenes/boot, menu, select, match, training; src/combat para máquina de estados, frame data, input buffer, colisiones; src/ai para CPU; src/ui para HUD; src/net para futura red. Recursos de luchador cargados desde JSON validado y convertidos a recursos tipados. Simulación independiente de render, RNG con semilla, snapshots de estado y replay de inputs. No acoplar efectos visuales a lógica de daño. Tests headless de comandos, bloqueo, agarres, colisiones simultáneas, KO y determinismo. Exportar Windows, macOS, Linux y web según compatibilidad verificada.

