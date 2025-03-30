CozyStats.init_fake_history = function()
  CozyStats.RUN_HISTORY = {}
  CozyStats.RUN_HISTORY[G.SETTINGS.profile] = {
    {
      name='Blue #2', seed='ASDFJK', ante_reached=9, high_score=1900, stake=2,
      antes={
        {
          blinds={
            {
              blind='Small Blind',
              hands={
                {
                  score={
                    score=19000,
                    mult=1638,
                    chip=230,
                    hand='Four of a Kind',
                    lvl=3
                  },
                  jokers={{k='j_raised_fist'},{k="j_gros_michel",e="foil"},{k="j_brainstorm"}},
                  played={{f='H_K',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_Q'}},
                  held={{f='S_A',m='m_steel',e='holo',s='Red'},{f='S_A',m='m_steel',s='Red'},{f='S_A',m='m_steel'},{f='S_Q'},{f='S_T'},{f='C_2'},{f='H_2',d=1},{f='S_2'}}
                }
              }
            }
          }
        }
      }
    },
    {
      name='Higher score', seed='ASDFJK', ante_reached=9, high_score=27911123718631, stake=2,
      antes={
        {
          blinds={
            {
              blind='Big Blind',
              hands={
                {
                  score={
                    score=27911123718631,
                    mult=6202471937,
                    chip=4500,
                    hand='Flush Five',
                    lvl=9
                  },
                  jokers={{k='j_raised_fist'},{k="j_gros_michel",e="foil"},{k="j_brainstorm"},{k="j_trousers",a={mult=666}},{k="j_supernova"}},
                  played={{f='H_K',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_Q',s='Red'}},
                  held={{f='H_A'},{f='H_A'},{f='H_A'}}
                }
              }
            }
          }
        }
      }
    },
    {
      name='Checkered #1', seed='EXPERIM', ante_reached=3, high_score=1500,
      antes={
        {blinds={
          {blind='bl_small', hands={
            {
              score={score=111670,mult=60,chip=500,hand='Two Pair',lvl=2},
              jokers={{k='j_greedy_joker'},{k='j_fibonacci'}},
              played={{f='D_A',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_Q',s='Red'}},
              held={{f='D_A'},{f='H_A'},{f='H_A'}}
            },
            {
              score={score=112670,mult=70,chip=500,hand='Two Pair',lvl=3},
              jokers={{k='j_greedy_joker'},{k='j_hack'}},
              played={{f='D_2',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_J',s='Gold'}},
              held={{f='D_A'},{f='H_A'},{f='H_2'}}
            },
            {
              score={score=113670,mult=70,chip=500,hand='Two Pair',lvl=5},
              jokers={{k='j_greedy_joker'},{k='j_odd_todd'}},
              played={{f='D_3',m='m_mult',e='foil'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_J',s='Gold'}},
              held={{f='D_A'},{f='H_A'},{f='H_3'}}
            },
          }},
          {blind='bl_big', hands={
            {
              score={score=121670,mult=600,chip=500,hand='Two Pair',lvl=2},
              jokers={{k='j_greedy_joker'},{k='j_fibonacci'},{k='j_gros_michel'}},
              played={{f='D_A',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_Q',s='Red'}},
              held={{f='D_A'},{f='H_2'},{f='H_A'}}
            },
            {
              score={score=122670,mult=70,chip=500,hand='Two Pair',lvl=3},
              jokers={{k='j_greedy_joker'},{k='j_hack'},{k='j_gros_michel'}},
              played={{f='D_2',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_J',s='Gold'}},
              held={{f='D_A'},{f='H_2'},{f='H_2'}}
            },
            {
              score={score=123670,mult=70,chip=500,hand='Two Pair',lvl=5},
              jokers={{k='j_greedy_joker'},{k='j_odd_todd'},{k='j_cavendish'}},
              played={{f='D_3',m='m_mult',e='foil'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_J',s='Gold'}},
              held={{f='D_A'},{f='H_2'},{f='H_3'}}
            },
          }},
          {blind='bl_ox', hands={
            {
              score={score=131670,mult=703,chip=500,hand='Two Pair',lvl=31},
              jokers={{k='j_greedy_joker'},{k='j_fibonacci'},{k='j_cavendish'}},
              played={{f='D_A',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_Q',s='Red'}},
              held={{f='D_A'},{f='H_3'},{f='H_A'}}
            },
            {
              score={score=132670,mult=70,chip=500,hand='Two Pair',lvl=3},
              jokers={{k='j_greedy_joker'},{k='j_hack'},{k='j_cavendish'}},
              played={{f='D_2',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_J',s='Gold'}},
              held={{f='D_A'},{f='H_3'},{f='H_2'}}
            }
          }},
        }},
        {blinds={
          {blind='bl_small', hands={
            {
              score={score=111670,mult=60,chip=500,hand='Two Pair',lvl=2},
              jokers={{k='j_lusty_joker'},{k='j_fibonacci'}},
              played={{f='D_A',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_Q',s='Red'}},
              held={{f='H_2'},{f='H_A'},{f='H_A'}}
            },
            {
              score={score=112670,mult=70,chip=500,hand='Two Pair',lvl=3},
              jokers={{k='j_lusty_joker'},{k='j_hack'}},
              played={{f='D_2',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_J',s='Gold'}},
              held={{f='D_2'},{f='H_A'},{f='H_2'}}
            },
            {
              score={score=113670,mult=70,chip=500,hand='Two Pair',lvl=5},
              jokers={{k='j_lusty_joker'},{k='j_odd_todd'}},
              played={{f='D_3',m='m_mult',e='foil'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_J',s='Gold'}},
              held={{f='D_2'},{f='H_A'},{f='H_3'}}
            },
          }},
          {blind='bl_big', hands={
            {
              score={score=121670,mult=600,chip=500,hand='Two Pair',lvl=2},
              jokers={{k='j_lusty_joker'},{k='j_fibonacci'},{k='j_gros_michel'}},
              played={{f='D_A',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_Q',s='Red'}},
              held={{f='H_2'},{f='H_2'},{f='H_A'}}
            },
            {
              score={score=122670,mult=70,chip=500,hand='Two Pair',lvl=3},
              jokers={{k='j_lusty_joker'},{k='j_hack'},{k='j_gros_michel'}},
              played={{f='D_2',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_J',s='Gold'}},
              held={{f='D_2'},{f='H_2'},{f='H_2'}}
            },
            {
              score={score=123670,mult=70,chip=500,hand='Two Pair',lvl=5},
              jokers={{k='j_lusty_joker'},{k='j_odd_todd'},{k='j_cavendish'}},
              played={{f='D_3',m='m_mult',e='foil'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_J',s='Gold'}},
              held={{f='D_2'},{f='H_2'},{f='H_3'}}
            },
            {
              score={score=123670,mult=70,chip=500,hand='Two Pair',lvl=6},
              jokers={{k='j_lusty_joker'},{k='j_scary_face'},{k='j_cavendish'}},
              played={{f='D_3',m='m_mult',e='foil'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_J',s='Gold'}},
              held={{f='D_2'},{f='H_2'},{f='H_4'}}
            },
          }},
          {blind='bl_ox', hands={
            {
              score={score=131670,mult=703,chip=500,hand='Two Pair',lvl=31},
              jokers={{k='j_lusty_joker'},{k='j_fibonacci'},{k='j_cavendish'}},
              played={{f='D_A',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_Q',s='Red'}},
              held={{f='H_2'},{f='H_3'},{f='H_A'}}
            },
            {
              score={score=132670,mult=70,chip=500,hand='Two Pair',lvl=3},
              jokers={{k='j_lusty_joker'},{k='j_hack'},{k='j_cavendish'}},
              played={{f='D_2',m='m_lucky'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_J',s='Gold'}},
              held={{f='D_2'},{f='H_3'},{f='H_2'}}
            }
          }},
        }},
        {blinds={
          {blind='bl_small', hands={
            {
              score={score=311670,mult=60,chip=500,hand='Two Pair',lvl=2},
              jokers={{k='j_onyx_agate'},{k='j_fibonacci'}},
              played={{f='C_A',m='m_bonus'},{f='H_K',m='m_mult',e='foil'},{f='H_Q'},{f='H_Q',s='Red'}},
              held={{f='C_3'},{f='H_A'},{f='H_A'}}
            }
          }}
        }}
      }
    }
  }
end