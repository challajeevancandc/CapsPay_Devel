package com.capspay.service.symmetry;

import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.dto.symmetry.PayCalcGrossWagesDTO;
import com.capspay.dto.symmetry.PayCalcRequestDto;
import com.capspay.dto.symmetry.PayCalcRequestWrapper;
import com.capspay.dto.symmetry.PayCalcResponseDto;
import org.springframework.web.bind.annotation.RequestBody;

import java.math.BigDecimal;
import java.util.List;

public interface PayCalcService {
    String generatePayCalc(PayCalcRequestWrapper payCalcRequestWrapper, Integer userId, Long invGrpId) throws Exception;
    Boolean processPayCalcResponse(PayCalcResponseDto responseDto, List<PayCalcGrossWagesDTO> grossList, Integer userId, BigDecimal exchangeRate, Long invGrpId) throws Exception;
    Boolean calculateCanadaTaxes(Long invGrpId, Integer userId)throws Exception;
    void reduceUSTaxBasedOnCanada(Long invGrpId, Integer userId)throws Exception;

}
