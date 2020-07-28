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
			if (v != null && v) {
				return 'YES';
			} else if (v != null && !v) {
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
		name : 'isKeyed',
		type : 'bool',
		convert : function(v, record) {
			if (v != null && v) {
				return 'YES';
			} else if (v != null && !v) {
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
		name : 'isAuditSent',
		type : 'bool',
		convert : function(v, record) {
			if (v != null && v) {
				return 'YES';
			} else if (v != null && !v) {
				return 'NO';
			}
		}
	}, {
		name : 'auditSent',
		type : 'string'
	}, {
		name : 'isFollowedUp',
		type : 'bool',
		convert : function(v, record) {
			if (v != null && v) {
				return 'YES';
			} else if (v != null && !v) {
				return 'NO';
			}
		}
	}, {
		name : 'followedUp',
		type : 'string'
	}, {
		name : 'notes',
		type : 'string'
	}, {
		name : 'isQCQA',
		type : 'bool',
		convert : function(v, record) {
			if (v != null && v) {
				return 'YES';
			} else if (v != null && !v) {
				return 'NO';
			}
		}
	}, {
		name : 'qcqaUpdatedBy',
		type : 'string'
	}, {
		name : 'qcqaUpdatedUser',
		type : 'string'
	}]
});