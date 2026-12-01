:-module(vanilline, [prove/1
                    ,prove/3
                    ,prove/4
                    ,prove/5
                    ,prove_super/3
                    ]).

:-use_module(project_root(configuration)).
:-use_module(lib(encapsulation/encapsulation)).
:-use_module(lib(lifting/lifting)).

/** <module> An inductive, second-order Prolog meta-interpreter.

This is Vanilline, a very simple, and limited, version of Vanilla, the
learning and reasoning engine used in Louise and Poker.

Unlike Vanilla, Vanilline stores entire clauses with ground arguments as
derived during a proof.  This has the effect that some proof leaves
cannot be reached and therefore some programs, that correctly accept the
positive examples, cannot be learned.

Vanilline doesn't do anything with negative examples.  Its only role is
to demonstrate the inductive use of a Prolog meta-interpreter modified
to resolve with second-order definite clauses.

Example query:

==
112 ?- listing(path:m/3).
m(edge, a, b).
m(edge, a, c).
m(edge, c, d).
m(edge, d, e).
m(edge, e, f).
m(edge, c, f).
m(_P, X, Y) :-
    m(_Q, X, Y).
m(P, X, Y) :-
    m(_Q, X, Z),
    m(P, Z, Y).

true.

113 ?- _Sig = [path/2,inv/2], _K = 8, G = m(path,a,f), prove(G, _K, _Sig, [], _Ss), excapsulated_clauses(_Sig,_Ss,_Es), lifted_program(_Es,_Ls), sort(_Ls,_Rs), forall(member(_Ds,_Rs), (numbervars(_Ds), writeln(_Ds))).
path(A,B):-edge(A,B)
path(A,B):-edge(A,C),path(C,B)
path(A,B):-path(A,B)
G = m(path, a, f) ;
inv(A,B):-edge(A,B)
inv(A,B):-edge(A,C),inv(C,B)
path(A,B):-inv(A,B)
path(A,B):-path(A,B)
G = m(path, a, f) ;
inv(A,B):-path(A,B)
path(A,B):-edge(A,B)
path(A,B):-edge(A,C),path(C,B)
path(A,B):-inv(A,B)
path(A,B):-path(A,B)
G = m(path, a, f) ;
inv(A,B):-edge(A,B)
inv(A,B):-edge(A,C),inv(C,B)
inv(A,B):-inv(A,B)
path(A,B):-inv(A,B)
path(A,B):-path(A,B)
G = m(path, a, f)
==

*/


%!      prove_super(?Goal,+Limit,+Signature) is nondet.
%
%       Prove a Goal and print out the learned hypothesis.
%
%       Put everything together: learning, excapsulation, lifting.
%
%       Example query:
%
%       ==
%       ?- _Sig = [path/2,inv/2], _K = 3, G = m(path,a,f), prove_super(G, _K, _Sig).
%       path(A,B):-edge(A,B)
%       path(A,B):-edge(A,C),path(C,B)
%       path(A,B):-path(A,B)
%       G = m(path, a, f) ;
%       inv(A,B):-edge(A,B)
%       inv(A,B):-edge(A,C),inv(C,B)
%       path(A,B):-inv(A,B)
%       G = m(path, a, f) ;
%       path(A,B):-edge(A,B)
%       path(A,B):-edge(A,C),path(C,B)
%       G = m(path, a, f) .
%       ==
%
prove_super(G,K,Sig):-
        prove(G,K,Sig,[],Cs)
        ,excapsulated_clauses(Sig,Cs,Es)
        ,lifted_program(Es,Ls)
        %,sort(Ls,Rs)
        ,setof(R,
               Ls^(member(R,Ls)
                  ,numbervars(R)
                  )
              ,Rs
              )
        ,forall(member(C,Rs)
               ,write_term(C,[numbervars(true)
                             ,quoted(true)
                             ,fullstop(true)
                             ,nl(true)
                             ])
               ).


%!      prove(:Literals,+Limit,+Signature,+Acc,-Bind) is nondet.
%
%       Prove a stack of Literals.
%
%       Signature is a list of predicate indicators Functor/Arity of the
%       head literals of clauses added to Acc.
%
%       A depth-bounded Prolog meta-interpreter modified to store a
%       trace of a refutation sequence as a list of clauses whose head
%       litearls have predicate symbols in Signature.
%
%       Literals is a Prolog term (L1, ..., Ln) where each Li is a
%       literal to be proved by meta-interpretation.
%
%       Limit is the maximum length of a refutation sequence in Acc.
%
%       Acc is an accumulator of clauses in refutation sequences.
%
%       Bind is bound to Acc at the end of successful execution.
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


%!      signature_predicate(+Clause,+Signature,+Acc,-New_Acc) is det.
%
%       Decide whether to store a Clause in an Accumulator.
%
%       Clause is a definite clause Head :- Body forming part of the
%       current refutation sequence.  This predicate decides whether
%       Clause will be added to Acc or not.
%
%       Signature is a list of predicate indicators Functor/Arity.
%       Clause is added to Acc only if the head literal of Clause
%       is a member of Signature.
%
%       Acc is an accumulator of clauses in refutation sequences.
%
%       New_Acc is either [Clause|Acc] if Clause has a head literal with
%       a predicate symbol in Signature, or just Acc otherwise.
%
signature_predicate((L:-B),Sig,Acc,[(L:-B)|Acc]):-
        signature_predicate(L,Sig).
signature_predicate((L:-_B),Sig,Acc,Acc):-
        \+ signature_predicate(L,Sig).


%!      signature_predicate(+Literal,+Signature) is det.
%
%       True when Literal's Functor/Arity is in Signature.
%
signature_predicate(L,Sig):-
        literal_terms(L,S)
        ,member(S,Sig).


%!      literal_terms(+Literal,+Functor_Arity) is det.
%
%       Extract the Functor/Arity of a Literal.
%
%       Simpler wrapper around =../2 to deal with encapsulated literals.
%
%       Functor_Arity is a term F/A, the functor and arity of Literal.
%
%       Literal may be an encapsulated literal.  In that case the
%       literal is first ex-capsulated before its functor and arity are
%       returned.
%
literal_terms(L,S/N):-
        L =.. [m,S|As]
        ,length(As,N)
        ,!.
literal_terms(L,S/N):-
        L =.. [S|As]
        ,S \== m
        ,length(As,N).



%!      prove(:Literals,+Limit,+Acc,-Bind) is nondet.
%
%       Prove a stack of Literals.
%
%       A depth-bounded Prolog meta-interpreter modified to store a
%       trace of a refutation sequence.
%
%       Literals is a Prolog term (L1, ..., Ln) where each Li is a
%       literal to be proved by meta-interpretation.
%
%       Limit is the maximum length of a refutation sequence in Acc.
%
%       Acc is an accumulator of clauses in refutation sequences.
%
%       Bind is bound to Acc at the end of successful execution.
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



%!      prove(:Literals,+Acc,-Bind) is nondet.
%
%       Prove a stack of Literals.
%
%       A Prolog meta-interpreter modified to store a trace of a
%       refutation sequence.
%
%       Literals is a Prolog term (L1, ..., Ln) where each Li is a
%       literal to be proved by meta-interpretation.
%
%       Acc is an accumulator of clauses in refutation sequences.
%
%       Bind is bound to Acc at the end of successful execution.
%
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



%!      prove(:Literals,+Acc,-Bind) is nondet.
%
%       Prove a stack of Literals.
%
%       A bog-standard "vanilla" Prolog meta-interpreter.
%
%       Literals is a Prolog term (L1, ..., Ln) where each Li is a
%       literal to be proved by meta-interpretation.
%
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
