% \\ sortörés

:- module(futtat, []).



%Törlés
response(_,torles,Param,_,_, [
	delete(id2),
    div(align='left', paragraph(id2, ''))
]):- !.

%Memóriaszöveg törlése
response(_,torlesmem,Param,_,_, [
	delete(id3),
    div(align='right', paragraph(id3, ''))
    
]):- !.



response(_,futtat,Params,Sin,Sout,RESULT):- !,
    szovegkeres(Params, id1, Tartalom),
    
    RESULT=[
            set_field(id1,""),
            delete(id2),
            paragraph(id2, Sout)
            ],
    (Tartalom = '' ->
        Eredmenylista = [], Kimenet=''
    ;   atom_to_term(Tartalom, Term, Valtozok),                 
        
        valtozok(Valtozok, V),
        valtozonev(Valtozok, Nevek),
        findall(V, Term, Eredmenylista),
        valtozo_eredmeny(Nevek, Eredmenylista, Osszerendelt),                        
        
        readall(Osszerendelt, K),

        (length(Eredmenylista, 0) -> Kimenet = ["A futás eredménye: False",\\]
        ;   Kimenet = ["A futás eredménye:",\\,K]
        ),
        
        (var(Sin) -> Sout = [Kimenet]
        ;   Sout = [Kimenet|Sin]
        )
    )
.


%kiszedi a változókat és visszaadja egy listába
valtozok([],[]).
valtozok([_=Valt|HL], [Valt|L]):- valtozok(HL,L).

valtozonev([],[]).
valtozonev([Nev=_|HL], [Nev|L]):- valtozonev(HL,L).

readall([],[]).
readall([H|HL], [Form|FL]):-
    readeredmeny(H,F1),
    Form = [F1, \\],
    readall(HL, FL)
    .


formaz([],[],[]).
formaz([N|NL], [E|EL], [N=E|L]):- formaz(NL, EL, L).

valtozo_eredmeny(_, [], []).
valtozo_eredmeny(Nevek, [H|E], [R|L]):- 
    formaz(Nevek, H, R),
    valtozo_eredmeny(Nevek, E, L)
    .

response(_,futtatossz,Params,Sin,Sin,RESULT):- !,
    szovegkeres(Params, id1, Tartalom),
    RESULT=[
            set_field(id1,""),
            append_children(id2, [Kimenet]),
            append_children(id3, [Tartalom_sortoressel])
            ],
    (Tartalom = '' ->
        Eredmenylista = [], Kimenet="",
        Tartalom_sortoressel=''
    ;   
        read_all_terms(Tartalom, Terms),
        findall(X, (member(E, Tartalom), X=E), O),

        term_to_atom(Tartalom, T),
                
        atomic_list_concat(AL, '\n', T),                                        
        
        add_sortores(AL, TS),
        
        Tartalom_sortoressel = TS,
        
        (assert_all_terms(Terms)->  
            Szoveg = "Összes Sikeres hozzáadás", Kimenet = [Szoveg,\\]            
        ;   Kimenet = ["Hiba a hozzáadás során",\\]
        )
    )
.

add_sortores([], '').
add_sortores([H|HL], [H,\\|Tartalom_sortoressel]):- add_sortores(HL, Tartalom_sortoressel).


% adds a new line after every list member

call_all_terms([]).
call_all_terms([H|Terms]):- call(H), call_all_terms(Terms).

assert_all_terms('').
assert_all_terms([H|Terms]):- assert(H), assert_all_terms(Terms).

% reads all terms from an atom, and gives back a list with the terms
read_all_terms('', ''):- !.

read_all_terms(In, [Term1|Terms]):-

    read_term_from_atom(In, Term1, [subterm_positions(term_position(_From, To, _FFrom, _FTo, _SubPos))]),
    atom_length(In, InL),
    To1 is To + 1,
    Length is InL - To1,
    sub_atom(In, To1, Length, _After, SubAtom),
    read_all_terms(SubAtom, Terms).


readeredmeny([],[]).
readeredmeny([Nev=H|HL], [AH|L]):- term_to_atom(H, Atom), atom_concat(Nev, ' = ', Egyenlo), atom_concat(Egyenlo, Atom, SAH), AH = [SAH, \\], readeredmeny(HL, L).



% alap weboldal
response(_,[],_,_Sin,_Sout, [
    button(futtat, 'Futtatás', [padding(0)]),
    button(futtatossz, 'Eljárások hozzáadása', [padding(0), style(valami)]),
    button(torles, 'Kimenet törlése', [style(danger)]),    
    button(torlesmem, 'Memória törlése', [style(danger)]),    
    \\,
    
    text_area(id1, '', ''),
    div(align='right', paragraph(id3, '')),
    div(align='left', paragraph(id2, ''))
    
    %paragraph(id3, '') % TODO jobb oldalt az oldalon legyen
    %set_key_action(id1, futtat, ['Enter'])
]).



%visszaadja azt idhez tartozó textbox szövegét
% szovegkeres(L, ID, -).
szovegkeres([ID-Szoveg|_], ID, Szoveg):- !.
szovegkeres([_|Lista], ID, Szoveg):- szovegkeres(Lista, ID, Szoveg).