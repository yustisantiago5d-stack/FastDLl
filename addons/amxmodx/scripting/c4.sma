// ************************************************************************************ //
#include <amxmodx>
#include <csx>
 
#define PLUGIN_NAME "C4"
#define PLUGIN_VERSION "1.5"
#define PLUGIN_AUTHOR "WarTroyan"
#define TASK_MAIN 652450
// ************************************************************************************ //
 
new bool:is_c4_planted = false
new bomb_timer, timer_pcvar
new bool:is_exploded = false
new bool:is_defused = false
new g_announce_sync
new r, g, b, fx, s
// ************************************************************************************ //
public plugin_init()
{
          register_plugin(PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR)
 
          timer_pcvar = get_cvar_pointer("mp_c4timer")
 
          register_logevent("new_round", 2, "1=Round_Start");
          register_logevent("round_end", 2, "1=Round_End");
 
          g_announce_sync = CreateHudSyncObj()
}
 
public new_round()
{
          bomb_timer = -1
          remove_task(TASK_MAIN)
          is_c4_planted = false
          is_exploded = false
          is_defused = false
}
 
public round_end()
{
          bomb_timer = -1
          remove_task(TASK_MAIN)
}
 
public bomb_planted(id)
{
          bomb_timer = get_pcvar_num(timer_pcvar) - 1
          is_c4_planted = true
          set_task(1.0, "hud_countdown", TASK_MAIN, "", 0, "b")
}
 
public bomb_defused(id)
{
          if(is_c4_planted)
          {
                    remove_task(TASK_MAIN)
                    is_c4_planted = false
                    is_defused = true
                    hud_exp_def()
          }
}
 
public bomb_explode()
{
          if(is_c4_planted)
          {
                    remove_task(TASK_MAIN)
                    is_c4_planted = false
                    is_exploded = true
                    hud_exp_def()
          }
}
 
public hud_exp_def()
{
          if(is_exploded)
          {
                    r = 220
                    g = 100
                    b = 0
                    s = 1
          }
          if(is_defused)
          {
                    r = 0
                    g = 100
                    b = 220
                    s = 0
          }
          show_exp_def(r, g, b, s)
}
 
public hud_countdown()
{   
          if(!is_c4_planted)
          {
                    remove_task(TASK_MAIN)
                    return
          }
 
          if(bomb_timer > 0)
          {
                    if(bomb_timer > 13)
                    {
                              r = 0
                              g = 255
                              b = 0
                              fx = 0

                    } else if(bomb_timer > 7 && bomb_timer < 13) {
                              r = 255
                              g = 255
                              b = 0
                              fx = 0

                    } else if(bomb_timer < 7) {
                              r = 255
                              g = 0
                              b = 0
                              fx = 1
                    }
 
                    show_countdown(bomb_timer, r, g, b, fx)
 
                    --bomb_timer
          }
}
 
show_countdown(c4time, red, green, blue, effect)
{
          set_hudmessage(red, green, blue, -1.0, 0.80, effect, 1.0, 1.0, 0.01, 0.01, -2)
          ShowSyncHudMsg(0, g_announce_sync, "C4: %d", c4time)
          return PLUGIN_CONTINUE
}
 
show_exp_def(red, green, blue, status)
{
          new stmsg[128]
          format(stmsg, 127, "El C4 ha %s^n[GANAN LOS %s]", status ? "estallado" : "sido defuseado", status ? "TERRORISTAS" : "ANTI-TERRORISTAS")
          set_hudmessage(red, green, blue, -1.0, 0.80, 2, 1.0, 5.0, 0.01, 0.01, -1)
          ShowSyncHudMsg(0, g_announce_sync, "%s", stmsg)
          return PLUGIN_CONTINUE
} 
// ************************************************************************************ //