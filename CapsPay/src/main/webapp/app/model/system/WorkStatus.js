/**
 * This is Work Status model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.WorkStatus', {
	extend : 'Ext.data.Model',
	idProperty : 'workStatusId',
	fields : [{
		name : 'workStatusId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'contractType',
		type : 'string'
	}, {
		name : 'contractTypeId',
		type : 'int'
	}, {
		name : 'unionLocalId',
		type : 'int'
	}, {
		name : 'workStatus',
		type : 'string',
		convert : function(v, record) {
			return (v == undefined ? "" : v.toUpperCase());
		}
	}, {
		name : 'workStatusDescription',
		type : 'string'
	}, {
		name : 'workStatusOrder',
		type : 'int'
	}, {
		name : 'isHideFromInternalUsers',
		type : 'int'
	}, {
		name : 'isHideFromExternalUsers',
		type : 'int'
	},  {
		name : 'isShowPensionGross',
		type : 'int'
	},  {
		name : 'isShowPensionUnits',
		type : 'int'
	},  {
		name : 'isDisallowInOutTimes',
		type : 'int'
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
		name : 'userId',
		type : 'string'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}]
});