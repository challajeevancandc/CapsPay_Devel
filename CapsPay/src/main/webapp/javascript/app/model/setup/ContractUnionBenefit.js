/**
 * setup contract union benefit group model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionBenefit', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'effectiveDate'
	}, {
		name : 'unionId'
	}, {
		name : 'description'
	}, {
		name : 'benefitGroup'
	}, {
		name : 'unionCode'
	}, {
		name : 'rateGroup'
	}, {
		name : 'productionCode'
	}, {
		name : 'updateCount'
	}, {
		name : 'updateUser'
	}, {
		name : 'updateDateTime'
	}, {
		name : 'deleted'
	} ]

});