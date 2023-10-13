package com.capspay.controller.setup;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.setup.ClientNotAllowedTitlesDto;
import com.capspay.service.setup.ClientNotAllowedTitlesService;
import com.capspay.dto.combo.ContractComboDto;
@RestController
public class ClientNotAllowedTitlesController extends ErrorHandlingController {
	
	@Autowired
	ClientNotAllowedTitlesService clientNotAllowedTitlesService;
	// To get the grid&form  data
	@RequestMapping(value = "clientNotAllowedTitlesController/getClientNotAllowedTitlesList",  method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientNotAllowedTitlesDto> getClientNotAllowedTitlesList( ClientNotAllowedTitlesDto clientNotAllowedTitlesDto)throws Exception{
		return clientNotAllowedTitlesService.getClientNotAllowedTitlesList(clientNotAllowedTitlesDto);
	}
	// To get contract name list for gridContractNameCmb combo
	@RequestMapping(value = "clientNotAllowedTitlesController/getContractComboList",  method = RequestMethod.POST,headers = "Accept=application/json")
	public@ResponseBody
	List<ContractComboDto> getContractComboList( ClientNotAllowedTitlesDto clientNotAllowedTitlesDto) throws Exception{
		return clientNotAllowedTitlesService.getContractComboList(clientNotAllowedTitlesDto);
	} 
	// To save or Update isNotAllowedNotAllowedForCorp
	@RequestMapping(value = "clientNotAllowedTitlesController/saveOrUpdateClientNotAllowedTitles",method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientNotAllowedTitlesDto saveOrUpdateClientNotAllowedTitles(@RequestBody ClientNotAllowedTitlesDto clientNotAllowedTitlesDto ) throws Exception {
		
		clientNotAllowedTitlesDto = encodeClass(ClientNotAllowedTitlesDto.class ,clientNotAllowedTitlesDto);       
		return clientNotAllowedTitlesService.saveOrUpdateClientNotAllowedTitles(clientNotAllowedTitlesDto);	
	}
}
