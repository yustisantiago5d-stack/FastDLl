#include <amxmodx>
#include <amxmisc>
#include <cstrike>
#include <fun>

#define adtime	 100.0

new pcvar_Advertise
new pcvar_Display

public plugin_init()
{
	register_plugin("Rs_Score", "1.0", "ZoneView-Giorland")
	
	//You may type /resetscore or /restartscore
	register_clcmd("say /resetscore", "reset_score")
	register_clcmd("say /restartscore", "reset_score")
	register_clcmd("say /rs", "reset_score")
	register_clcmd("say_team /rs", "reset_score")
	register_clcmd("say rs", "reset_score")
	register_clcmd("say_team rs", "reset_score")
	register_clcmd("say reiniciar", "reset_score")
	
	//This command by default will be set at 0
	//Change it to 1 in server.cfg if you want
	//A message to be shown to advertise this.
	pcvar_Advertise = register_cvar("sv_rsadvertise", "0")
	//This command by default is also 0
	//Change it to 1 in server.cfg if you want
	//It to show who reset their scores when they do it
	pcvar_Display = register_cvar("sv_rsdisplay", "1")
	
	if(get_cvar_num("sv_rsadvertise") == 1)
	{
		set_task(adtime, "advertise", _, _, _, "b")
	}
}

public reset_score(id)
{
	//These both NEED to be done twice, otherwise your frags wont
	//until the next round
	cs_set_user_deaths(id, 0)
	set_user_frags(id, 0)
	cs_set_user_deaths(id, 0)
	set_user_frags(id, 0)
	
	if(get_pcvar_num(pcvar_Display) == 1)
	{
		new name[33]
		get_user_name(id, name, 32)
		chatcolor(0, "!g[!yVyM!g] !team%s !gReiniciaste !yTu !gScore a !y0 !gFaranduPerra!!", name)
}
	else
	{
		chatcolor(id, "")
	}
	return PLUGIN_HANDLED
}

public advertise()
{
new name[32];
set_hudmessage(0, 0, 85, -1.0, -1.0, 0, 6.0, 12.0)
show_hudmessage(0, "Amigo %s Coloca Rs en say Para llevar tu Score a 0", name)

}

public client_putinserver(id)
{
	if(get_pcvar_num(pcvar_Advertise) == 1)
	{
		set_task(10.0, "connectmessage", id, _, _, "a", 1)
	}
}

public connectmessage(id)
{
	if(is_user_connected(id))
	{
	new name [33]
	get_user_name(id, name, 32)
	client_print(id, print_chat, "Usuario, %s Escriba Rs Para Restar su Score", name)
	client_print(id, print_chat, "Player, %s Escribe Rs & Reinicia Tu Score facilmente", name)
	}
}

stock chatcolor(id, const input[], any:...)
{
    static count, players[32], msg[191], msgSayText;
    vformat(msg, 190, input, 3)   
    
    if (!msgSayText)
        msgSayText = get_user_msgid("SayText");

    replace_all(msg, 190, "!g", "^4")
    replace_all(msg, 190, "!y", "^1")
    replace_all(msg, 190, "!team", "^3")
    
    if (id)
    {
        players[0] = id;
        count = 1;
    }
    else
        get_players(players, count, "c");

    for (new i = 0; i < count; i++)
    {
        message_begin(MSG_ONE_UNRELIABLE, msgSayText, _, players[i])
        write_byte(players[i]);
        write_string(msg);
        message_end();
    }
}
