package com.capspay.model.system;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.*;


@NamedQueries({
        @NamedQuery(name = "NonSymmCit.getNSymmCitizenList",
                query = "SELECT f FROM NonSymmetryTaxCitizenStatus f WHERE f.deleted = 0 and f.nonSymmetryTaxId =:nonSymmetryTaxId")
})
@Entity
@Table(name = "Pr_Tax_Non_Symmetry_Citizen_Status")
@Data
@Setter
@Getter
public class NonSymmetryTaxCitizenStatus implements Serializable {

    private static final long serialVersionUID = 9008975011471560979L;

    public static final String GET_NON_SYMM_CITIZEN_STATUS_BY_TAX_NON_SYMM_ID = "NonSymmCit.getNSymmCitizenList";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Tax_Non_Symmetry_Citizen_Status_id")
    private Integer nonSymmetryTaxCitizenStatusId;

    @Column(name = "Tax_Non_Symmetry_Id")
    private Integer nonSymmetryTaxId;

    @Column(name = "Tax_Non_Symmetry_Citizen_Status")
    private String nonSymmetryTaxCitizenStatus;

    @Column(name = "Is_Deleted")
    private Integer deleted;

    @Column(name = "Update_Count")
    private Integer updateCount;

    @Column(name = "Updated_On")
    private Date updateDatetime;

    @Column(name = "Updated_By")
    private Integer updateUser;
}
