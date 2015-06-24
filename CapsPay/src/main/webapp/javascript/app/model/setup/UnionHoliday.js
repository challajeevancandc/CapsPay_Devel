/**
 * setup union holiday model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.UnionHoliday', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'id'
	}, {
		name : 'idUnionHoliday'
	}, {
		name : 'holidayCode'
	}, {
		name : 'holidayName'
	}, {
		name : 'idContract'
	}, {
		name : 'idUnionLocal'
	}, {
		name : 'idHolidayDef'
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