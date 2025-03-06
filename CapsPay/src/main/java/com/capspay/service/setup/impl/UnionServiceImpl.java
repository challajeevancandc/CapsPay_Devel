package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import com.capspay.dao.common.CommonDao;
import com.capspay.service.redis.RedisService;
import com.capspay.utils.CommonUtil;
import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.UnionDao;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.setup.UnionDto;
import com.capspay.model.setup.Union;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.UnionService;

/**
 * 
 * @author svangara
 * 
 */
@Service(value = "unionService")
@Transactional
public class UnionServiceImpl extends ConcurrencyControllServiceUtility implements UnionService {

	private static final Logger logger = LoggerFactory.getLogger(UnionServiceImpl.class);

	@Autowired
	UnionDao unionDao;

	@Autowired
	RedisService redisService;

	@Autowired
	CommonDao commonDao;

	@Override
	public List<UnionDto> getUnionList() throws Exception {
		logger.info("UnionServiceImpl -> getUnionList");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			Map<Integer, UnionDto> unionMap = new LinkedHashMap<>();
			List<UnionDto> unionDtos = new ArrayList<UnionDto>();

			unionMap =  redisService.getCachedEntity("unions", UnionDto.class);
			if(unionMap != null && !unionMap.isEmpty()){
				unionDtos = unionMap.values().stream().collect(Collectors.toList());
				commonDao.saveAPILog(methodName, "fetchUnions", "Data fetched from Redis cache with count: "+unionMap.size(), null);
			}else{
				unionDtos = unionDao.getUnionList();
				commonDao.saveAPILog(methodName, "fetchUnions", "Unable to fetch data from Redis, data fetched from Database", null);
				unionMap = unionDtos.stream()
						.collect(Collectors.toMap(UnionDto::getUnionLocalId, e -> e));
				redisService.addEntityInCache("unions", unionMap);
				commonDao.saveAPILog(methodName, "AddUnionsToCache", "Added unions entity to Redis cache", null);
			}

			return unionDtos;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public UnionDto saveOrUpdateUnion(UnionDto unionDto) throws Exception {
		logger.info("UnionServiceImpl -> saveOrUpdateUnion");
		Integer rowInUse = 0;
		Integer isNewRecord = 0;
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			if(CommonUtil.nullCheck(unionDto.getUnionLocalId()) ==0){
				isNewRecord = 1;
			}
			Union union = new Union();
			if (unionDto.getDeleted() == 1) {
				rowInUse = this.unionDao.checkUnionIsInUseOrNot(unionDto.getUnionLocalId());
			}
			if (rowInUse > 0) {
				unionDto.setUpdateCount(-2);
				unionDto.setDeleted(0);
				union.setDeleted(0);
			} else {
				//Concurrency Control
				if (unionDto.getUnionLocalId() != null && unionDto.getUnionLocalId() > 0) {
					union = getEntityById(Union.class, unionDto.getUnionLocalId());
					checkConcurrencyControl(union.getUpdateCount(), unionDto.getUpdateCount());
				}
				BeanUtils.copyProperties(unionDto, union);
				
				//save/Update/Delete Union
				if (union.getUnionLocalId() == null || union.getUnionLocalId() < 1) {
					union.setUnionLocalId(null);
					union.setUpdateCount(0);
				} else {
					union.setUpdateCount(unionDto.getUpdateCount() + 1);
				}
				union.setUpdateDatetime(new Date());

				union = this.unionDao.saveOrUpdateUnion(union);
				BeanUtils.copyProperties(union, unionDto);
				if(isNewRecord == 1) {
					Map<Integer, UnionDto> unionMap = new LinkedHashMap<>();
					List<UnionDto> unionDtos = new ArrayList<UnionDto>();

					unionMap =  redisService.getCachedEntity("unions", UnionDto.class);
					if(unionMap != null && !unionMap.isEmpty()) {
						unionDtos = unionMap.values().stream().collect(Collectors.toList());
						unionDto.setRowNum(unionDtos.get(unionDtos.size() - 1).getRowNum() + 1);
					}
					redisService.addKeyInCache("unions", unionDto.getUnionLocalId(), unionDto);
					commonDao.saveAPILog(methodName,"Saving Union","New union saved to redis with unionLocalId" + unionDto.getUnionLocalId(),unionDto.getUpdateUser()+"");
				}else if (unionDto.getDeleted() == 1) {
					redisService.deleteCachedKey("unions",union.getUnionLocalId());
					commonDao.saveAPILog(methodName,"Deleting Union","Union Deleted from redis with unionLocalId" + unionDto.getUnionLocalId(),unionDto.getUpdateUser()+"");
				} else{
					UnionDto unionObj = redisService.getCachedKey("unions", unionDto.getUnionLocalId(), UnionDto.class);
					if(unionObj != null){
						unionDto.setRowNum(unionObj.getRowNum());
					}
					redisService.updateCachedKey("unions",unionDto.getUnionLocalId(),unionDto);
					commonDao.saveAPILog(methodName,"Updating Union","Union Updated in redis with unionLocalId" + unionDto.getUnionLocalId(),unionDto.getUpdateUser()+"");
				}

			}
			return unionDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<UnionComboDto> getUnionComboList(String filterParam) throws Exception {
		logger.info("UnionServiceImpl -> getUnionComboList");
		try {
			List<UnionComboDto> unionComboList = unionDao.getUnionComboList(filterParam);
			return unionComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<UnionComboDto> getUnionComboListByContractType(String contractType) throws Exception {
		logger.info("UnionServiceImpl -> getUnionComboListByContractType");
		try {
			List<UnionComboDto> unionComboListByContractType = unionDao.getUnionComboListByContractType(contractType);
			return unionComboListByContractType;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<UnionComboDto> getUnionComboListForDeductions(String unionId) throws Exception {
		logger.info("UnionServiceImpl -> getUnionComboListForDeductions");
		try {
			List<UnionComboDto> unionComboList = unionDao.getUnionComboListForDeductions(unionId);
			return unionComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	@Override
	public List<UnionComboDto> getUnionLocalComboListForTimecard( Integer clientId, Integer projectId, Integer locationId, String contractType, Integer isHRCSchedules) throws Exception {
		logger.info("UnionServiceImpl -> getUnionLocalComboListForTimecard");
		try {
			List<UnionComboDto> unionLocalComboList = unionDao.getUnionLocalComboListForTimecard(clientId, projectId, locationId, contractType, isHRCSchedules);
			return unionLocalComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<Map<String, Object>> getAllUnionsByParams(String filter, Integer rowCount, Integer startIndex) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Map<Integer, UnionDto> unionMap = new LinkedHashMap<>();
		List<UnionDto> unionDtos = new ArrayList<UnionDto>();
		List<Map<String, Object>> result = new ArrayList<>();

		String finalFilter  = (filter == null || filter.trim().isEmpty()) ? null : filter.trim().toLowerCase();

		unionMap =  redisService.getCachedEntity("unions", UnionDto.class);
		if(unionMap != null && !unionMap.isEmpty()){
			commonDao.saveAPILog(methodName,"fetchUnionsByParams","Union data fetched from Redis cache with count: "+unionMap.size(),null);
			int recordCount = (int) unionMap.values().stream()
					.filter(union -> (finalFilter == null || finalFilter.isEmpty()) || union.getUnionId() != null && union.getUnionId().toLowerCase().contains(finalFilter.trim().toLowerCase())).count();

			unionDtos = unionMap.values().stream()
					.filter(union -> (finalFilter == null || finalFilter.isEmpty()) || union.getUnionId() != null && union.getUnionId().toLowerCase().contains(finalFilter.trim().toLowerCase()))
					.sorted(Comparator.comparing(UnionDto::getUnionId))
					.skip(((startIndex != null ? startIndex : 1) - 1L) * (rowCount != null ? rowCount : 50))
					.limit(rowCount != null ? rowCount : 50)
					.collect(Collectors.toList());

			List<UnionDto> finalUnionDtos = unionDtos;
			result = unionDtos.stream()
					.map(union -> {
						Map<String, Object> map = new HashMap<>();
						map.put("unionLocalId", union.getUnionLocalId());
						map.put("unionId", union.getUnionId());
						map.put("description", union.getDescription());
						map.put("totalCount", recordCount);
						return map;
					})
					.collect(Collectors.toList());
			commonDao.saveAPILog(methodName,"fetchUnionsByParams","Union Data fetched from Redis cache with total count: "+recordCount,null);
		}else{
			commonDao.saveAPILog(methodName,"fetchUnionsByParams","Union Data fetched from database",null);
			result =  unionDao.getAllUnionsByParams(filter, rowCount, startIndex);
		}
		return result;
	}

	public void setUnionDao(UnionDao unionDao) {
		this.unionDao = unionDao;
	}

}
