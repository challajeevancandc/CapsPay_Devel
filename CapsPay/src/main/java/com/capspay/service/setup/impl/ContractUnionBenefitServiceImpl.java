package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractUnionBenefitDao;
import com.capspay.dto.setup.ContractUnionBenefitDto;
import com.capspay.model.setup.ContractUnionBenefit;
import com.capspay.model.setup.BenefitGroup;
import com.capspay.service.setup.ContractUnionBenefitService;

@Service(value = "contractUnionBenefitService")
@Transactional
public class ContractUnionBenefitServiceImpl implements ContractUnionBenefitService {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionBenefitServiceImpl.class);

	@Autowired
	ContractUnionBenefitDao contractUnionBenefitDao;

	/**
	 * Get all ContractUnionBenefit values from database and assign it to list of
	 * ContractUnionBenefit dtos.
	 */
	@Override
	public List<ContractUnionBenefitDto> getContractUnionBenefitList(final Long contractUnionId) {
		List<ContractUnionBenefit> contractUnionBenefitList = contractUnionBenefitDao.getContractUnionBenefitList(contractUnionId);
		logger.info("ContractUnionBenefitServiceImpl -> getContractUnionBenefitList");
		List<ContractUnionBenefitDto> contractUnionBenefitDtoList = new ArrayList<ContractUnionBenefitDto>();
		for (ContractUnionBenefit contractUnionBenefit : contractUnionBenefitList) {
			ContractUnionBenefitDto contractUnionBenefitDto = new ContractUnionBenefitDto();
			BeanUtils.copyProperties(contractUnionBenefit, contractUnionBenefitDto);
			
			BenefitGroup benefitGroup = contractUnionBenefit.getBenefitGroupObj();
			contractUnionBenefitDto.setBenefitGroup(benefitGroup.getBenefitGroup());
			contractUnionBenefitDto.setDescription(benefitGroup.getDescription());
			contractUnionBenefitDtoList.add(contractUnionBenefitDto);
		}
		return contractUnionBenefitDtoList;
	}
	

	/**
	 * adding/updating  ContractUnionBenefit values to database.
	 */

	@Override
	public ContractUnionBenefitDto saveOrUpdateContractUnionBenefit(ContractUnionBenefitDto contractUnionBenefitDto) {
		ContractUnionBenefit contractUnionBenefit = new ContractUnionBenefit();
		BeanUtils.copyProperties(contractUnionBenefitDto, contractUnionBenefit);
		if (contractUnionBenefit.getContractUnionBenefitId() == null || contractUnionBenefit.getContractUnionBenefitId() < 1) {
			contractUnionBenefit.setContractUnionBenefitId(null);
			contractUnionBenefit.setUpdateCount(0);
			contractUnionBenefit.setCreateDatetime(new Date());
		}
		else{
			contractUnionBenefit.setUpdateCount(contractUnionBenefitDto.getUpdateCount()+1);
		}
		contractUnionBenefit.setUpdateDatetime(new Date());
		contractUnionBenefit = this.contractUnionBenefitDao.saveOrUpdateContractUnionBenefit(contractUnionBenefit);
		logger.info("ContractUnionBenefitServiceImpl -> saveOrUpdateContractUnionBenefit");
		BeanUtils.copyProperties(contractUnionBenefit, contractUnionBenefitDto);
		//getting the benefit group based upon benefit group id
		if(contractUnionBenefitDto.getDeleted() != 1){
			BenefitGroup benefitGroup = this.contractUnionBenefitDao.getBenefitGroupById(contractUnionBenefit.getBenefitGroupId());
			contractUnionBenefitDto.setBenefitGroup(benefitGroup.getBenefitGroup());
			contractUnionBenefitDto.setDescription(benefitGroup.getDescription());
		}
		return contractUnionBenefitDto;
	}

	public void setContractUnionBenefitDao(ContractUnionBenefitDao contractUnionBenefitDao) {
		this.contractUnionBenefitDao = contractUnionBenefitDao;
	}

}
