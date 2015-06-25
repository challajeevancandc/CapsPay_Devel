/**
 * Admin's setup - Deduction Limit model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.DeductionLimit', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'symmetryTaxId'
	}, {
		name : 'class'
	}, {
		name : 'year'
	}, {
		name : 'ytdLimit'
	}, {
		name : 'minAgeForCatchUp'
	}, {
		name : 'catchUpLimit'
	}, {
		name : 'updateDateTime'
	}, {
		name : 'updateUser'
	}, {
		name : 'updateCount'
	}, {
		name : 'deleted'
	} ]

});