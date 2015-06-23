/**
 * setup contract-union-deduction model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ContractUnionDeduction', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'priority'
	}, {
		name : 'description'
	}, {
		name : 'effectiveDate'
	}, {
		name : 'deductionType'
	}, {
		name : 'rate'
	}, {
		name : 'ytdLimit'
	}, {
		name : 'active'
	}, {
		name : 'updateDateTime'
	}, {
		name : 'deleted'
	} ]

});