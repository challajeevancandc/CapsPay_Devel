CREATE PROCEDURE CapsPay.usp_get_111_project_client_rules
    (
        @ClientId  INT,
        @ProjectId INT
    )
AS
    BEGIN
        SET NOCOUNT ON;

        ;WITH ClientBase
        AS (   SELECT
                   clc.Client_Id,
                   ISNULL(clc.Is_111_MP_Approved, 0)               AS is111MpApproved,
                   ISNULL(clc.Is_111_Line_Producer_OT_Approved, 0) AS is111LineProducerOtApproved
               FROM
                   CapsPay.Cl_Client clc WITH (NOLOCK)
               WHERE
                   clc.Client_Id = @ClientId
                   AND clc.Is_Deleted = 0),
              ProjectRules
        AS (   SELECT
                       proj.Client_Id,
                       ISNULL(proj.Is_111_MP_Approved, 0)               AS projis111MpApproved,
                       ISNULL(proj.Is_111_Line_Producer_OT_Approved, 0) AS projis111LineProducerOtApproved,
                       CAST(ot.Is_111_Line_Producer_OT_Approved AS INT) AS projOtRule,
                       CAST(mp.Is_111_MP_Approved AS INT)               AS projMpRule
               FROM
                       CapsPay.Cl_Project                 proj WITH (NOLOCK)
                   JOIN
                       CapsPay.Cl_Project_Contract        pc WITH (NOLOCK)
                           ON pc.Project_Id = proj.Project_Id
                              AND pc.Is_Deleted = 0
                   LEFT JOIN
                       CapsPay.Hg_Ot_Rule_Assignment      ot WITH (NOLOCK)
                           ON ot.Contract_Id = pc.Contract_Id
                              AND ot.Is_Deleted = 0
                   LEFT JOIN
                       CapsPay.Hg_Meal_Penalty_Assignment mp WITH (NOLOCK)
                           ON mp.Contract_Id = pc.Contract_Id
                              AND mp.Is_Deleted = 0
               WHERE
                       proj.Project_Id = @ProjectId
                       AND proj.Client_Id = @ClientId
                       AND proj.Is_Deleted = 0),
              ClientOtRules
        AS (   SELECT
                       cc.Client_Id,
                       MAX(CAST(hg.Is_111_Line_Producer_OT_Approved AS INT)) AS clientOtRule
               FROM
                       CapsPay.Cl_Client_Contract    cc WITH (NOLOCK)
                   JOIN
                       CapsPay.Hg_Ot_Rule_Assignment hg WITH (NOLOCK)
                           ON hg.Contract_Id = cc.Contract_Id
                              AND hg.Is_Deleted = 0
               WHERE
                       cc.Is_Deleted = 0
                       AND cc.Client_Id = 19295
               GROUP BY
                       cc.Client_Id),
              ClientMpRules
        AS (   SELECT
                       cc.Client_Id,
                       MAX(CAST(hmp.Is_111_MP_Approved AS INT)) AS clientMpRule
               FROM
                       CapsPay.Cl_Client_Contract         cc WITH (NOLOCK)
                   JOIN
                       CapsPay.Hg_Meal_Penalty_Assignment hmp WITH (NOLOCK)
                           ON hmp.Contract_Id = cc.Contract_Id
                              AND hmp.Is_Deleted = 0
               WHERE
                       cc.Is_Deleted = 0
                       AND cc.Client_Id = @ClientId
               GROUP BY
                       cc.Client_Id)
        SELECT
            /* ================= CLIENT FLAGS ================= */
                cb.is111MpApproved                                                         AS clIs111MpApproved,
                cb.is111LineProducerOtApproved                                             AS clIs111LineProducerOtApproved,
                pr.projis111MpApproved,
                pr.projis111LineProducerOtApproved,
                --  pr.,
                --pr.is111LineProducerOtApproved,
                /* ================= OT RULE ================= */
                COALESCE(IIF(pr.projOtRule = 1, pr.projOtRule, NULL), cot.clientOtRule, 0) AS oTRuleIs111LineProducerOtApproved,

                /* ================= MP RULE ================= */
                COALESCE(IIF(pr.projMpRule = 1, pr.projMpRule, NULL), cmp.clientMpRule, 0) AS mPRuleIs111MpApproved
        FROM
                ClientBase    cb
            LEFT JOIN
                ProjectRules  pr
                    ON pr.Client_Id = cb.Client_Id
            LEFT JOIN
                ClientOtRules cot
                    ON cot.Client_Id = cb.Client_Id
            LEFT JOIN
                ClientMpRules cmp
                    ON cmp.Client_Id = cb.Client_Id;
    END;
GO