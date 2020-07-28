/**
 * Main->Eor-WorkList model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.WorkList', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'eorId',
		type : 'int'
	}, {
		name : 'officeId',
		type : 'int'
	}, {
		name : 'officeName',
		type : 'string'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'projectName',
		type : 'string'
	}, {
		name : 'projectId',
		type : 'int'
	}, {
		name : 'batchId',
		type : 'int'
	}, {
		name : 'coordinatorId',
		type : 'int'
	}, {
		name : 'coordinatorName',
		type : 'string'
	}, {
		name : 'dueDate',
		type : 'date',
		convert : function(v, record) {
			if (v != null) {
				return Ext.util.Format.date(new Date(record.data.dueDate), Helper.getDefaultDateFormat());
			}
		}
	}, {
		name : 'batchArrivalDate',
		type : 'string'
	}, {
		name : 'workStartDate',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.workStartDate), Helper.getDefaultDateFormat());
		}
	}, {
		name : 'numberOfTimecards',
		type : 'int'
	}, {
		name : 'isMasterfiled',
		type : 'bool'
	}, {
		name : 'masterfiledUpdatedBy',
		type : 'string'
	}, {
		name : 'masterfiledUpdatedUser',
		type : 'string'
	}, {
		name : 'isKeyed',
		type : 'bool'
	}, {
		name : 'keyedUpdatedUser',
		type : 'string'
	}, {
		name : 'keyedUpdatedBy',
		type : 'string'
	}, {
		name : 'isAuditSent',
		type : 'bool'
	}, {
		name : 'auditSent',
		type : 'string'
	}, {
		name : 'isFollowedUp',
		type : 'bool'
	}, {
		name : 'followedUp',
		type : 'string'
	}, {
		name : 'batchStatus',
		type : 'string'
	}, {
		name : 'notes',
		type : 'string'
	}, {
		name : 'isQCQA',
		type : 'bool'
	}, {
		name : 'qcqaUpdatedBy',
		type : 'string'
	}, {
		name : 'qcqaUpdatedUser',
		type : 'string'
	}, {
		name : 'batchTotalGross',
		type : 'float'
	}]
});