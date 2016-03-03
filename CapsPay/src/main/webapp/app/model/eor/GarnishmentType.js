/**
 * EmployeeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.GarnishmentType', {
	extend : 'Ext.data.Model',
	idProperty : 'garnishmentTypeId',
	fields : [ {
		name : 'garnishmentTypeId',
		type : 'int'
	}, {
		name : 'garnishmentType',
		type : 'string'
	}, {
		name : 'garnishmentTypeDescription',
		type : 'string'
	}, {
		name : 'valueNumber',
		type : 'float'
	}, {
		name : 'glAccount',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}
	]
});