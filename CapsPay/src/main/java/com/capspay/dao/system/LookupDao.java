package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.model.system.AMDepartment;
import com.capspay.model.system.BenefitProject;
import com.capspay.model.system.BenefitSubProject;
import com.capspay.model.system.Budget;
import com.capspay.model.system.ClientType;
import com.capspay.model.system.ContractType;
import com.capspay.model.system.Lookup;
import com.capspay.model.system.ProjectCategory;
import com.capspay.model.system.ProjectSpecialRule;

public interface LookupDao {

	List<LookupDto> getAllLookupDetails();

	Lookup addLookupForm(Lookup lookup);
	
	AMDepartment saveOrUpdateAMDepartment(AMDepartment amDepartment);
	
	BenefitProject saveOrUpdateBenefitProject(BenefitProject benefitProject);
	
	BenefitSubProject saveOrUpdateBenefitSubProject(BenefitSubProject benefitSubProject);
	
	Budget saveOrUpdateBudget(Budget budget);
	
	ClientType saveOrUpdateClientType(ClientType clientType);
	
	ContractType saveOrUpdateContractType(ContractType contractType);
	
	ProjectCategory saveOrUpdateProjectCategory(ProjectCategory projectCategory);
	
	ProjectSpecialRule saveOrUpdateProjectSpecialRule(ProjectSpecialRule projectSpecialRule);

	List<LookupComboDto> getLookupComboList(String lookupName);
	
	List<LookupComboDto> getLookUpTableListForProject(Integer clientId, Integer eorId, Integer contractTypeId);

	List<LookupComboDto> getProjectSpecialRuleList(Integer clientId,Integer projectId) throws Exception;
}
