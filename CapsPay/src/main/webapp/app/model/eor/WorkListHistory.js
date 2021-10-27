/**
 * Main->Eor-WorkListHistory model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.eor.WorkListHistory', {
	extend : 'Ext.data.Model',
	fields : [{
		name : 'isMasterfiled',
		type : 'bool',
		convert : function(v, record) {
			if (v != null && v == 1) {
				return 'YES';
			} else if (v != null && v == 0) {
				return 'NO';
			}
		}
	}, {
		name : 'masterfiledUpdatedBy',
		type : 'string'
	}, {
		name : 'masterfiledUpdatedUser',
		type : 'string'
	}, {
		name : 'masterfiledUpdatedOn',
		type : 'string'
	}, {
		name : 'isKeyed',
		type : 'bool',
		convert : function(v, record) {
			if (v != null && v == 1) {
				return 'YES';
			} else if (v != null && v == 0) {
				return 'NO';
			}
		}
	}, {
		name : 'keyedUpdatedUser',
		type : 'string'
	}, {
		name : 'keyedUpdatedBy',
		type : 'string'
	}, {
		name : 'keyedUpdatedOn',
		type : 'string'
	}, {
		name : 'isAuditSent',
		type : 'bool',
		convert : function(v, record) {
			if (v != null && v == 1) {
				return 'YES';
			} else if (v != null && v == 0) {
				return 'NO';
			}
		}
	}, {
		name : 'auditSent',
		type : 'string'
	}, {
		name : 'auditSentUpdatedOn',
		type : 'string'
	}, {
		name : 'isFollowedUp',
		type : 'bool',
		convert : function(v, record) {
			if (v != null && v == 1) {
				return 'YES';
			} else if (v != null && v == 0) {
				return 'NO';
			}
		}
	}, {
		name : 'followedUp',
		type : 'string'
	}, {
		name : 'followedUpUpdatedOn',
		type : 'string'
	}, {
		name : 'notes',
		type : 'string'
	}, {
		name : 'notesUpdatedOn',
		type : 'string'
	}, {
		name : 'isQCQA',
		type : 'bool',
		convert : function(v, record) {
			if (v != null && v == 1) {
				return 'YES';
			} else if (v != null && v == 0) {
				return 'NO';
			}
		}
	}, {
		name : 'qcqaUpdatedBy',
		type : 'string'
	}, {
		name : 'qcqaUpdatedUser',
		type : 'string'
	}, {
		name : 'qcqaUpdatedOn',
		type : 'string'
	}, {
		name : 'isClientApproved',
		type : 'bool',
		convert : function(v, record) {
			if (v != null && v == 1) {
				return 'YES';
			} else if (v != null && v == 0) {
				return 'NO';
			}
		}
	}, {
		name : 'clientApprovedOn',
		type : 'string'
	}, {
		name : 'clientApprovedUpdatedOn',
		type : 'string'
	}, {
		name : 'auditSentTime',
		type : 'string'
	}]
});