:-module(vanilline, [prove/1
                    ,prove/3
                    ,prove/4
                    ,prove/5
                    ]).

:-use_module(project_root(configuration)).

prove(true,_K,_Sig,Ss,Ss):-
        !.
prove((L,Ls),K,Sig,Acc,Bind):-
        prove(L,K,Sig,Acc,Acc_)
        ,prove(Ls,K,Sig,Acc_,Bind).
prove(L,K,Sig,Acc,Bind):-
        L \= (_,_)
        ,L \= true
        ,clause(L,B)
        ,signature_predicate((L:-B),Sig,Acc,Acc_)
        ,length(Acc_, J)
        ,J =< K
        ,prove(B,K,Sig,Acc_,Bind).


signature_predicate((L:-B),Sig,Acc,[(L:-B)|Acc]):-
        signature_predicate(L,Sig).
signature_predicate((L:-_B),Sig,Acc,Acc):-
        \+ signature_predicate(L,Sig).


signature_predicate(L,Sig):-
        literal_terms(L,S,_Args)
        ,member(S,Sig).


literal_terms(L,S,As):-
        L =.. [m,S|As]
        ,!.
literal_terms(L,S,As):-
        L =.. [S|As]
        ,S \== m.


prove(true,_K,Ss,Ss):-
        !.
prove((L,Ls),K,Acc,Bind):-
        prove(L,K,Acc,Acc_)
        ,prove(Ls,K,Acc_,Bind).
prove(L,K,Acc,Bind):-
        L \= (_,_)
        ,L \= true
        ,clause(L,B)
        ,length([(L:-B)|Acc], J)
        ,J =< K
        ,prove(B,K,[(L:-B)|Acc],Bind).


prove(true,Ss,Ss):-
        !.
prove((L,Ls),Acc,Bind):-
        prove(L,Acc,Acc_)
        ,prove(Ls,Acc_,Bind).
prove(L,Acc,Bind):-
        L \= (_,_)
        ,L \= true
        ,clause(L,B)
        ,prove(B,[(L:-B)|Acc],Bind).


prove(true):-
        !.
prove((L,Ls)):-
        prove(L)
        ,prove(Ls).
prove(L):-
        L \= (_,_)
        ,L \= true
        ,clause(L,B)
        ,prove(B).
