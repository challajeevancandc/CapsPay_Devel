package com.capspay.service.eor.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.ExcitementBannerDao;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.eor.SystemStatusDto;
import com.capspay.model.eor.SystemStatus;
import com.capspay.service.eor.ExcitementBannerService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collections;
import java.util.Date;
import java.util.List;

@Service(value = "excitementBannerService")
@Transactional
public class ExcitementBannerServiceImpl implements ExcitementBannerService {
    @Autowired
    ExcitementBannerDao excitementBannerDao;

    @Autowired
    CommonDao commonDao;

    @Override
    public SystemStatusDto getExcitementBanner() throws Exception {
        return excitementBannerDao.getExcitementBanner();
    }

    @Override
    public List<ClientComboDto> getSubscribedClientList(Integer eorId) throws Exception {
        return excitementBannerDao.getSubscribedClientList(eorId);
    }

    @Override
    public List<ClientComboDto> getUnSubscribedClientList(Integer eorId) throws Exception {
        return excitementBannerDao.getUnSubscribedClientList(eorId);
    }

    @Override
    public SystemStatusDto updateExcitementBannerMessage(SystemStatusDto systemStatus) throws Exception {
        SystemStatus sysStatus = commonDao.getEntityById(SystemStatus.class,1);
        sysStatus.setExcitementBannerMessage(systemStatus.getExcitmentBannerMessage());
        sysStatus.setUpdateUser(systemStatus.getUpdateUser());
        sysStatus.setUpdateCount(systemStatus.getUpdateCount()+1);
        sysStatus.setUpdateDatetime(new Date());
        return null;
    }

    public void setExcitementBannerDao(ExcitementBannerDao excitementBannerDao) {
        this.excitementBannerDao = excitementBannerDao;
    }
}
