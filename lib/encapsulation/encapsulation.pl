:-module(encapsulation, [examples_targets/2
			,encapsulated_clauses/2
                        ,list_tree/2
			,excapsulated_clauses/3
			]).

/** <module> Predicates to transform a MIL problem.

*/

%!	examples_targets(+Examples,-Targets) is det.
%
%	Extract symbols and arities from Examples of Targets.
%
%	Examples is a list of positive or negative examples,
%	encapsulated or not. Targets is a list of the predicate symbols
%	and arities of the target predicates in that list of examples.
%
examples_targets(Es,Ss):-
        setof(S
             ,E^Es^(member(E,Es)
                   ,symbol(E,S)
              )
             ,Ss).


%!	symbol(+Example,-Symbol) is det.
%
%	Derive the predicate symbol of an Example.
%
%	Example is a positive or negative example. It might be
%	encapsulated, or not. Symbol is a compound Symbol/Arity, the
%	symbol and arity of the Example's predicate (not m/n if
%	encapsulated).
%
symbol(H:-_B,F/A):-
	!
	,symbol(H,F/A).
symbol(:-E,F/A):-
% Encapsulated negative example.
        E =.. [m,F|As]
        ,!
        ,length(As,A).
symbol(:-H,F/A):-
% Not encapsulated negative example.
        functor(H,F,A)
        ,!.
symbol(E,F/A):-
% Encapsulated example.
        E =.. [m,F|As]
        ,!
        ,length(As,A).
symbol(H,F/A):-
% Not encapsulated example.
        functor(H,F,A).



%!	encapsulated_clauses(+Clauses, -Encapsulated) is det.
%
%	Encapsulate a list of Clauses.
%
encapsulated_clauses(Cs,Cs):-
% Already encapsulated.
	encapsulated(Cs)
	,!.
encapsulated_clauses(Cs,Cs_):-
	encapsulated_clauses(Cs, [], Cs_).

%!	encapsulated_clauses(+Clauses,+Acc,-Encapsulated) is det.
%
%	Business end of encapsulated_clauses/2.
%
encapsulated_clauses([],Acc,Cs):-
	reverse(Acc, Cs)
	,!.
encapsulated_clauses([C|Cs], Acc, Bind):-
	encapsulated_clause(C,C_)
	,encapsulated_clauses(Cs,[C_|Acc],Bind).


%!	encapsulated_clause(+Clause, -Encapsulated) is det.
%
%	Encapsulate a Clause.
%
encapsulated_clause(C, C_):-
	encapsulated_clause(C, [], C_).

%!	encapsulated_clause(+Clause, +Acc, -Encapsulated) is det.
%
%	Business end of encapsulated_clause/2.
%
encapsulated_clause(:-(H:-Bs),Acc,:-C_):-
% Negated definite clause; a negative example.
	!
	,encapsulated_clause(H:-Bs,Acc,C_).
encapsulated_clause(:-((L,Ls)),Acc,:-C_):-
% Definite goal; L is the first literal.
	!
	,L =.. [F|As]
	,L_ =.. [m|[F|As]]
	,encapsulated_clause(Ls,[L_|Acc],C_).
encapsulated_clause(:-(L),[],:-L_):-
% Definite goal: L is the single literal.
	!
	,L =.. [F|As]
	,L_ =.. [m|[F|As]].
encapsulated_clause(H:-B,[],H:-B):-
% Definite clause; H is the head of a built-in predicate.
	built_in_or_library_predicate(H)
	,!.
encapsulated_clause((L,Ls),Acc,C_):-
% Definite clause; L is a body literal that is an atom of a built-in
% predicate.
	built_in_or_library_predicate(L)
	,!
	,encapsulated_clause(Ls,[L|Acc],C_).
encapsulated_clause(L,Acc,H:-Bs):-
% Definite clause; L is a literal that is an atom of a built-in
% predicate.
%TODO: why H:-Bs? We might have a definite goal in Acc.
	L \= (_,_)
	,built_in_or_library_predicate(L)
	,reverse([L|Acc], Ls)
	,once(list_tree(Ls,(H,Bs)))
	,!.
encapsulated_clause(L,[],L):-
% Definite clause; L is an atom of a built-in predicate.
% The accumulator is empty
	L \= (_,_)
	,built_in_or_library_predicate(L)
	,!.
encapsulated_clause(H:-Bs,Acc,H_:-Bs_):-
% Definite clause; H is the head literal.
	!
	,H =.. [F|As]
	,H_ =.. [m|[F|As]]
	,encapsulated_clause(Bs,Acc,Bs_).
encapsulated_clause((L,Ls),Acc,C_):-
% Definite clause; L is the next body literal.
	!
	,L =.. [F|As]
	,L_ =.. [m|[F|As]]
	,encapsulated_clause(Ls,[L_|Acc],C_).
encapsulated_clause(L,[],L_):-
% Unit clause: the accumulator is empty.
	!
	,L =.. [F|As]
	,L_ =.. [m|[F|As]].
encapsulated_clause(L,Acc,Ls_):-
% Definite clause; L is the last body literal.
	L =.. [F|As]
	,L_ =.. [m|[F|As]]
	,reverse([L_|Acc], Ls)
	,once(list_tree(Ls,Ls_)).


%!	built_in_or_library_predicate(+Predicate) is det.
%
%	True for a built-in or autoloaded Predicate.
%
%	Thin wrapper around predicate_property/2. Used to decide what
%	programs to collect with closure/3 and what programs to
%	encapsulate.
%
built_in_or_library_predicate(H):-
	predicate_property(H, built_in)
	,!.
built_in_or_library_predicate(H):-
	predicate_property(H, autoload(_)).


%!	list_tree(?List, ?Tree) is det.
%
%	Convert between a list and a Prolog binary tree.
%
%	Tree is a Prolog term (L1,...,Ln). A binary tree, yes?
%
list_tree(Ls, Ts):-
	phrase(list_tree(Ts), Ls).


%!	list_tree(?Tree) is nondet.
%
%	Business end of clause_literals/2.
%
list_tree((T,Ts)) --> [T], list_tree(Ts).
list_tree((T:-Ts)) --> [T], list_tree(Ts).
list_tree(T) --> [T].



%!	excapsulated_clauses(+Target, +Clauses, -Excapsulated) is det.
%
%	Remove encapsulation from a list of Clauses.
%
%	Only clauses of the Target predicate or invented predicates
%	based on the Target predicate, are excapsulated- clauses of
%	metarules and background definitions are dropped silently.
%
excapsulated_clauses(T, Cs, Cs_):-
	excapsulated_clauses(T,Cs,[],Cs_).

%!	excapsulated_clauses(+Target,+Acc,-Excapsulated) is det.
%
%	Business end of excapsulated_clauses/3.
%
excapsulated_clauses(_T,[],Acc,Es):-
	reverse(Acc, Es)
	,!.
excapsulated_clauses(T,[C|Cs],Acc,Bind):-
	excapsulated_clause(T,C,C_)
	,!
	,excapsulated_clauses(T,Cs,[C_|Acc],Bind).
excapsulated_clauses(T,[_C|Cs],Acc,Bind):-
	excapsulated_clauses(T,Cs,Acc,Bind).


%!	excapsulated_clause(+Targets,+Clause,-Excapsulated) is det.
%
%	Excapsulate a single Clause of all learning Targets.
%
excapsulated_clause(T,C,C_):-
	excapsulated_clause(T,C,[],C_).

%!	excapsulated_clause(+Targets,+Clause,+Acc,-Excapsulated) is det.
%
%	Business end of excapsulated_clause/3.
%
excapsulated_clause(Ts,H:-Bs,Acc,Bind):-
% Definite clause; H is the head literal.
	H =.. [m|[S|As]]
	,length(As,A)
	,target_or_invention(Ts,S/A)
	,!
	,H_ =.. [S|As]
	,excapsulated_clause(Ts,Bs,[H_|Acc],Bind).
excapsulated_clause(Ts,(L,Ls),Acc,Bind):-
% Definite clause: L is the next body literal.
	!
	,L =.. [m|[F|As]]
	,L_ =.. [F|As]
	,excapsulated_clause(Ts,Ls,[L_|Acc],Bind).
excapsulated_clause(Ts,L,[],L_):-
% Unit clause: the accumulator is empty.
	!
        ,L =.. [m|[S|As]]
	,length(As, A)
	,target_or_invention(Ts,S/A)
	,ground(S)
	,L_ =.. [S|As].
excapsulated_clause(_Ts,(L),Acc,(H:-Bs)):-
% Definite clause: L is the last literal.
% We don't need to check the symbol again.
	L =.. [m|[F|As]]
	,L_ =.. [F|As]
	,reverse([L_|Acc],Ls)
	,once(list_tree(Ls,(H,Bs))).


%!	target_or_invention(+Targets,+Symbols) is det.
%
%	True when Symbols are Targets or inventions from Targets.
%
%	@tbd This expects that invented predicates' symbols will have
%	the same functor as the Target predicate but with a numeric
%	index appended to it by an underscore, '_'. This could be
%	enforced a little more strictly through the project.
%
%	TODO: pluralise.
%
target_or_invention(Ts,F/A):-
        memberchk(F/A,Ts)
	,!.
target_or_invention(_,S/_):-
	atom_chars(S,['$'|As])
	,number_chars(_N,As).


%!	encapsulated(+Terms) is det.
%
%	True when Terms is a list of encapsulated Prolog terms.
%
%	Used by auxiliaries of encapsulated_problem/5 to allow the
%	elements of an already encapsulated MIL problem being passed to
%	learning predicates.
%
%	@tbd Similar analysis of a (Prolog) term to see if it's
%	encapsulaed is done ad-hoc in many places in the code. Perhaps
%	find them and replace them? For instance, see symbol/2 which
%	extracts the predicate symbol of a possible encapsulated term.
%	This could definitely be combined with this predicate, for
%	insance this predicate could return the encapsulated predicate
%	symbol.
%
encapsulated(Ts):-
	Ts = [H:-_B|_]
	,functor(H,m,_)
	,!.
encapsulated(Ts):-
% A negated term - probably a negative example.
	Ts = [:-T|_]
	,functor(T,m,_)
	,!.
encapsulated(Ts):-
	Ts = [T|_]
	,functor(T,m,_).
