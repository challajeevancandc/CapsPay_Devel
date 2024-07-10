package com.capspay.service.symmetry;

import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.dto.symmetry.PayCalcGrossWagesDTO;
import com.capspay.dto.symmetry.PayCalcRequestDto;
import com.capspay.dto.symmetry.PayCalcRequestWrapper;
import com.capspay.dto.symmetry.PayCalcResponseDto;
import org.springframework.web.bind.annotation.RequestBody;

import java.util.List;

public interface PayCalcService {
    String generatePayCalc(PayCalcRequestWrapper payCalcRequestWrapper, List<PayCalcGrossWagesDTO> grossList ) throws Exception;
    void processPayCalcResponse(PayCalcResponseDto responseDto, List<PayCalcGrossWagesDTO> grossList ) throws Exception;
    List<TaxableGrossDto> calculateCanadaTaxes(Long invGrpId )throws Exception;

}
