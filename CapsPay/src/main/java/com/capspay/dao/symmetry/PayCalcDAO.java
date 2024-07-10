package com.capspay.dao.symmetry;

import com.capspay.dto.symmetry.PayCalcGrossWagesDTO;

import java.util.List;

public interface PayCalcDAO {
    List<PayCalcGrossWagesDTO> getCanadaTaxableGrossList(Long invoiceGroupId);

}
