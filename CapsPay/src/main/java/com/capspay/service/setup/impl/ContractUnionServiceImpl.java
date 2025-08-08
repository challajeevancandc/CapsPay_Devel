package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.setup.ContractUnionDto;
import com.capspay.model.setup.ContractUnion;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractUnionService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;

/**
 * 
 * @author apuppala
 * 
 */

@Service(value = "contractUnionService")
@Transactional
public class ContractUnionServiceImpl extends ConcurrencyControllServiceUtility implements ContractUnionService {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionServiceImpl.class);

	@Autowired
	ContractUnionDao contractUnionDao;

	@Override
	public List<ContractUnionDto> getContractUnionList(Integer contractId) throws Exception {
		logger.info("ContractUnionServiceImpl -> getContractUnionList");
		try {
			return contractUnionDao.getContractUnionList(contractId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ContractUnionDto saveOrUpdateContractUnion(ContractUnionDto contractUnionDto) throws Exception {
		logger.info("ContractUnionServiceImpl -> saveOrUpdateContractUnion");
		try {
			ContractUnion contractUnion = new ContractUnion();
			Integer cnt = 0;
			Integer isExistingcount = 0;
			
			//Checking Whether Contract-Union is in use Or not
			if (contractUnionDto.getDeleted() == 1) {
				cnt = contractUnionDao.checkContractUnionIsInUseOrNot(contractUnionDto.getUnionLocalId(), contractUnionDto.getContractId());
			}
			
			//Checking Duplicates
			if ((contractUnionDto.getDeleted() == 0)) {
				isExistingcount = contractUnionDao.checkContractUnionExistsOrNot(contractUnionDto.getUnionLocalId(), contractUnionDto.getContractId());
			}
			if (cnt != null && cnt > 0) {
				contractUnionDto.setUpdateCount(-2);
				contractUnionDto.setDeleted(0);
			} else if (isExistingcount > 0) {
				contractUnionDto.setUpdateCount(-1);
			} else {
				//Concurrency Control
				if (contractUnionDto.getContractUnionId() != null && contractUnionDto.getContractUnionId() > 0) {
					contractUnion = getEntityById(ContractUnion.class, contractUnionDto.getContractUnionId());
					checkConcurrencyControl(contractUnion.getUpdateCount(), contractUnionDto.getUpdateCount());
				}
				BeanUtils.copyProperties(contractUnionDto, contractUnion);
				
				//Save/Update/Delete Contract Union
				if (contractUnion.getContractUnionId() == null || contractUnion.getContractUnionId() < 1) {
					contractUnion.setContractUnionId(null);
					contractUnion.setUpdateCount(0);
				} else {
					contractUnion.setUpdateCount(contractUnionDto.getUpdateCount() + 1);
				}
				contractUnion.setUpdateDatetime(new Date());
				contractUnion = this.contractUnionDao.saveOrUpdateContractUnion(contractUnion);
				BeanUtils.copyProperties(contractUnion, contractUnionDto);
			}
			return contractUnionDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ContractUnionComboDto> getMissingContractUnionComboListByContractId(final Integer contractId) throws Exception {
		logger.info("ContractUnionServiceImpl -> getMissingContractUnionComboListByContractId");
		try {
			return contractUnionDao.getMissingContractUnionComboListByContractId(contractId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	@Override
	public ContractUnionDto copyUnion(Integer contractId, Integer unionLocalId, Integer contractIdTo, Integer unionLocalIdTo, Integer updateUser) throws Exception {
		logger.info("ContractUnionServiceImpl -> copyUnion");
		try {
			contractUnionDao.copyUnion(contractId, unionLocalId, contractIdTo, unionLocalIdTo, updateUser);
			return null;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ContractUnionComboDto> getContractUnionComboListByContractId(Integer contractId) throws Exception {
		logger.info("ContractUnionServiceImpl -> getContractUnionComboListByContractId");
		try {
			List<ContractUnionComboDto> contractUnionComboListByContractId = contractUnionDao.getContractUnionComboListByContractId(contractId);
			return contractUnionComboListByContractId;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	public String deleteContractUnion(List<ContractUnionDto> contractUnionDto) {
		logger.info("ContractUnionServiceImpl -> deleteContractUnion");
		try {
		this.contractUnionDao.deleteContractUnion(contractUnionDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}

	public void setContractUnionDao(ContractUnionDao contractUnionDao) {
		this.contractUnionDao = contractUnionDao;
	}

	@Override
	 public void checkContractUnionInUse(List<ContractUnionDto> contractUnionDto) throws Exception {
		Integer  contractUnionId =0;
		String errorMessageList = ""; 
		Map<String,String> errorList = new HashMap<String,String>();
		for(ContractUnionDto i: contractUnionDto) {
			contractUnionId  = i.getContractUnionId();
			errorList = contractUnionDao.checkContractUnionInUse(contractUnionId);
			if(errorList != null) {
				String errorMessage=" Contract Name : " +CommonUtil.emptyIfNullOrLiteralNull(errorList.get("contractName"))+" UnionId : "+CommonUtil.emptyIfNullOrLiteralNull(errorList.get("unionId"));
				errorMessageList= errorMessageList + ("".equals(errorMessageList) ? errorMessage : "\n"+errorMessage+"\n");
			}     	
		}
		if(!"".equals(errorMessageList)) {
			throw new Exception (errorMessageList+" are in use and can not be deleted");
		}
	}
}
