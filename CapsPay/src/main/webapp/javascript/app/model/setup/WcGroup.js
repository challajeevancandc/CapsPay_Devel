/**
 * setup - w/c group model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.WcGroup', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'wCGroup'
	}, {
		name : 'description'
	}, {
		name : 'revenueGlAcct'
	}, {
		name : 'expenseRatio'
	}, {
		name : 'isOtPremium'
	}, {
		name : 'isExcludeCorp'
	}, {
		name : 'isActive'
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