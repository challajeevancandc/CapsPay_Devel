UPDATE st
SET st.helptext = 'A-Single; B-Married, both spouses working; C-Married, one spouse working; D-Head of Household',
    st.listvalues = 'A=A,B=B,C=C,D=D'
FROM CapsPay.Symmetry_Taxes_State_Parms st
WHERE st.stateabbrev = 'GA'
      AND st.description = 'Filing Status'
      and st.is_deleted=0;




