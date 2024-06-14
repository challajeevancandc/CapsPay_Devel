package com.capspay.service.symmetry;

import com.capspay.dto.symmetry.PayCalcRequestDto;
import com.capspay.dto.symmetry.PayCalcRequestWrapper;

public interface PayCalcService {
    String generatePayCalc(PayCalcRequestWrapper payCalcRequestWrapper) throws Exception;

}
