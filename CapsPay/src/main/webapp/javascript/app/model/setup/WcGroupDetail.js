/**
 * setup - w/c group details model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.WcGroupDetail', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'state'
	}, {
		name : 'wcCode'
	}, {
		name : 'basedOnHours'
	}, {
		name : 'excludeCorps'
	}, {
		name : 'rate'
	}, {
		name : 'limit'
	}, {
		name : 'effectiveDate'
	}, {
		name : 'IdWcState'
	}, {
		name : 'IdWcCode'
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