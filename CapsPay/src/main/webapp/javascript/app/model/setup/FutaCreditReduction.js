/**
 * Admin's setup - Futa Credit Reduction model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.FutaCreditReduction', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'state'
	}, {
		name : 'effectiveDate'
	}, {
		name : 'year'
	}, {
		name : 'rate'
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