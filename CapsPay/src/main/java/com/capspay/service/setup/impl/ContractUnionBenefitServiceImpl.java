package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractUnionBenefitDao;
import com.capspay.dto.setup.ContractUnionBenefitDto;
import com.capspay.model.setup.BenefitGroup;
import com.capspay.model.setup.ContractUnionBenefit;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractUnionBenefitService;

@Service(value = "contractUnionBenefitService")
@Transactional
public class ContractUnionBenefitServiceImpl extends ConcurrencyControllServiceUtility implements ContractUnionBenefitService {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionBenefitServiceImpl.class);

	@Autowired
	ContractUnionBenefitDao contractUnionBenefitDao;

	@Override
	public List<ContractUnionBenefitDto> getContractUnionBenefitList(final Integer contractUnionId) throws Exception {
		logger.info("ContractUnionBenefitServiceImpl -> getContractUnionBenefitList");
		try {
			List<ContractUnionBenefit> contractUnionBenefitList = contractUnionBenefitDao.getContractUnionBenefitList(contractUnionId);
			List<ContractUnionBenefitDto> contractUnionBenefitDtoList = new ArrayList<ContractUnionBenefitDto>();
			for (ContractUnionBenefit contractUnionBenefit : contractUnionBenefitList) {
				ContractUnionBenefitDto contractUnionBenefitDto = new ContractUnionBenefitDto();
				BeanUtils.copyProperties(contractUnionBenefit,contractUnionBenefitDto);
				
				BenefitGroup benefitGroup = contractUnionBenefit.getBenefitGroupObj();
				contractUnionBenefitDto.setBenefitGroup(benefitGroup.getBenefitGroup());
				contractUnionBenefitDto.setDescription(benefitGroup.getDescription());
				contractUnionBenefitDtoList.add(contractUnionBenefitDto);
			}
			return contractUnionBenefitDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public ContractUnionBenefitDto saveOrUpdateContractUnionBenefit(ContractUnionBenefitDto contractUnionBenefitDto) throws Exception {
		logger.info("ContractUnionBenefitServiceImpl -> saveOrUpdateContractUnionBenefit");
		try {
			ContractUnionBenefit contractUnionBenefit = new ContractUnionBenefit();
			
			//Concurrency Control
			if (contractUnionBenefitDto.getContractUnionBenefitId() != null && contractUnionBenefitDto.getContractUnionBenefitId() > 0) {
				contractUnionBenefit = getEntityById(ContractUnionBenefit.class, contractUnionBenefitDto.getContractUnionBenefitId());
				checkConcurrencyControl(contractUnionBenefit.getUpdateCount(), contractUnionBenefitDto.getUpdateCount());
			}
			BeanUtils.copyProperties(contractUnionBenefitDto, contractUnionBenefit);
			
			//Save/Update/Delete
			if (contractUnionBenefit.getContractUnionBenefitId() == null || contractUnionBenefit.getContractUnionBenefitId() < 1) {
				contractUnionBenefit.setContractUnionBenefitId(null);
				contractUnionBenefit.setUpdateCount(0);
				contractUnionBenefit.setCreateDatetime(new Date());
			} else {
				contractUnionBenefit.setUpdateCount(contractUnionBenefitDto.getUpdateCount() + 1);
			}
			contractUnionBenefit.setUpdateDatetime(new Date());
			contractUnionBenefit.setBenefitGroupId(contractUnionBenefit.getBenefitGroupId() == null || contractUnionBenefit.getBenefitGroupId() == 0 ? null : contractUnionBenefit.getBenefitGroupId());
			contractUnionBenefit.setContractUnionId(contractUnionBenefit.getContractUnionId() == null || contractUnionBenefit.getContractUnionId() == 0 ? null : contractUnionBenefit.getContractUnionId());
			contractUnionBenefit = this.contractUnionBenefitDao.saveOrUpdateContractUnionBenefit(contractUnionBenefit);
			BeanUtils.copyProperties(contractUnionBenefit, contractUnionBenefitDto);
			
			// getting the benefit group based upon benefit group id
			if (contractUnionBenefitDto.getDeleted() != 1) {
				BenefitGroup benefitGroup = this.contractUnionBenefitDao.getBenefitGroupById(contractUnionBenefit.getBenefitGroupId());
				contractUnionBenefitDto.setBenefitGroup(benefitGroup.getBenefitGroup());
				contractUnionBenefitDto.setDescription(benefitGroup.getDescription());
			}
			return contractUnionBenefitDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setContractUnionBenefitDao(ContractUnionBenefitDao contractUnionBenefitDao) {
		this.contractUnionBenefitDao = contractUnionBenefitDao;
	}

}
