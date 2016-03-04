/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.MinorTrustFund', {
	extend : 'Ext.data.Model',
	idProperty : 'minorTrustFundId',
	fields : [ {
		name : 'minorTrustFundId',
		type : 'int'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'percentage',
		type : 'float'
	}, {
		name : 'minimumContractAmount',
		type : 'float'
	}, {
		name : 'cutOffAge',
		type : 'int'
	}, {
		name : 'isTalentOnly',
		type : 'int'
	}, {
		name : 'glAccount',
		type : 'string'
	} 
	]
});