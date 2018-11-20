/**
 * Eor Employee Head Tax Opt Out model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.EorEmployeeHeadTaxOptOut', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeHeadTaxOptOutId',
	fields : [{
		name : 'eorEmployeeHeadTaxOptOutId',
		type : 'int'
	}, {
		name : 'nonSymmetryTaxId',
		type : 'int'
	}, {
		name : 'taxTypeDescription',
		type : 'string'
	},  {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'effectiveDate',
		type : 'string'
	}, {
		name : 'notes',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	},
	 {
		name : 'inActive',
		type : 'int'
	},
	]
});