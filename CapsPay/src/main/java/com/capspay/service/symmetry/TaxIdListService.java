package com.capspay.service.symmetry;

import com.capspay.dto.symmetry.TaxIDListResponseDTO;

public interface TaxIdListService {

    void saveTaxItems(TaxIDListResponseDTO taxItemList) throws Exception;
}
