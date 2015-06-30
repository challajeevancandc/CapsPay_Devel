/**
 * Admin's setup - Benefit Group model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.BenefitGroup', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'benefitGroup'
	}, {
		name : 'description'
	}, {
		name : 'address1'
	}, {
		name : 'address2'
	}, {
		name : 'city'
	}, {
		name : 'state'
	}, {
		name : 'zip'
	}, {
		name : 'country'
	}, {
		name : 'phone1'
	}, {
		name : 'phone2'
	}, {
		name : 'fax'
	}, {
		name : 'email'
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