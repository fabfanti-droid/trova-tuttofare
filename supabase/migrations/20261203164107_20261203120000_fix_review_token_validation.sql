/*
# Fix verifica link recensione

## Obiettivo
Corregge la verifica dei link inviati ai clienti dopo una risposta del tuttofare.
La pagina pubblica della recensione non leggerà più direttamente la tabella privata delle richieste.

## Nuove funzioni
- `verifica_token_recensione(text)` — controlla un token valido e restituisce soltanto lo stato
  del token e il nome pubblico del tuttofare.

## Sicurezza
- La funzione usa `SECURITY DEFINER` con `search_path = public`.
- La funzione non restituisce email, messaggi, telefono o altri dati della richiesta.
- L'accesso diretto anonimo alla tabella `richieste_contatto` resta non autorizzato.
- La funzione è disponibile solo tramite l'API Supabase ai ruoli anonimo e autenticato.

## Note
1. Un token valido resta utilizzabile finché il cliente non invia la recensione.
2. Dopo l'invio, la funzione esistente `inserisci_recensione` invalida il token impostandolo a NULL.
3. La modifica non elimina né modifica i dati esistenti.
*/

CREATE OR REPLACE FUNCTION verifica_token_recensione(p_token text)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_nome_tuttofare text;
BEGIN
  SELECT nome_tuttofare
  INTO v_nome_tuttofare
  FROM richieste_contatto
  WHERE token_recensione = p_token
    AND risposta_inviata = true
  LIMIT 1;

  IF NOT FOUND THEN
    RETURN json_build_object(
      'valid', false,
      'error', 'Il link non è valido o è già stato utilizzato.'
    );
  END IF;

  RETURN json_build_object(
    'valid', true,
    'nome_tuttofare', COALESCE(v_nome_tuttofare, 'il tuttofare')
  );
END;
$$;

REVOKE EXECUTE ON FUNCTION verifica_token_recensione(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION verifica_token_recensione(text) TO anon, authenticated;
