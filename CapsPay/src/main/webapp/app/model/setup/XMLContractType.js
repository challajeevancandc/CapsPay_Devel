/**
 * Admin's setup - XML Contract Type model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.setup.XMLContractType', {
	extend : 'Ext.data.Model',
	idProperty : 'xmlContractTypeId',
	fields : [{
		name : 'xmlContractTypeId',
		type : 'int'
	}, {
		name : 'xmlContractTypeName',
		type : 'string'
	}]
});