Ext.define('CapsPay.model.batch.Timecard', {
	extend : 'Ext.data.Model',
	// idProperty : 'timecardHeaderId',
	fields : [{
		name : 'batchId',
		type : 'string'
	}, {
		name : 'projectEmployeeId',
		type : 'int'
	}, {
		name : 'clientEmployeeId',
		type : 'int'
	}, {
		name : 'contractUnionScheduleOccupationId',
		type : 'int'
	}, {
		name : 'timecardHeaderId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'eorEmployeeId',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'lastName',
		type : 'string'
	}, {
		name : 'firstName',
		type : 'string'
	}, {
		name : 'payFrequency',
		type : 'string'
	}, {
		name : 'workPeriod',
		type : 'string'
	}, {
		name : 'startOfWeek',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.startOfWeek), Helper.getDefaultDateFormat());
		}
	}, {
		name : 'occupationCode',
		type : 'string'
	}, {
		name : 'jobTitle',
		type : 'string'
	}, {
		name : 'totalGross',
		type : 'float'
	}, {
		name : 'estimatedGross',
		type : 'float'
	}, {
		name : 'timecardType',
		type : 'string'
	}, {
		name : 'notes',
		type : 'int',
		convert : function(value) {
			return (value == null || value == 0) ? "" : value;
		}
	}, {
		name : 'checkMemo',
		type : 'string'
	}, {
		name : 'previousTimecardType',
		type : 'string'
	}, {
		name : 'batchAdjustedFrom',
		type : 'int',
		convert : function(value) {
			return (value == null || value == 0) ? "" : value;
		}
	}, {
		name : 'batchAdjustedTo',
		type : 'int',
		convert : function(value) {
			return (value == null || value == 0) ? "" : value;
		}
	}, {
		name : 'adjustmentType',
		type : 'string'
	}, {
		name : 'voidType',
		type : 'string'
	}, {
		name : 'unions',
		type : 'string'
	}, {
		name : 'dueDate',
		type : 'date'
	}, {
		name : 'createdDate',
		type : 'date'
	}, {
		name : 'ssn',
		type : 'string'
	}, {
		name : 'workLocation',
		type : 'string'
	}, {
		name : 'isDoNotReCalculateEmployerTaxes',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Yes" : "No";
		}
	}, {
		name : 'isDoNotReCalculateEmployeeTaxes',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Yes" : "No";
		}
	}, {
		name : 'isDoNotReCalculateWorkersComp',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Yes" : "No";
		}
	}, {
		name : 'isDoNotReCalculateHandlingFees',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Yes" : "No";
		}
	}, {
		name : 'isReduceFWT',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Yes" : "No";
		}
	}, {
		name : 'isReduceSWT',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Yes" : "No";
		}
	}, {
		name : 'isResidentAddress',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Yes" : "No";
		}
	}, {
		name : 'isFederalStateW4s',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Yes" : "No";
		}
	}, {
		name : 'isForceMTFRefund',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Yes" : "No";
		}
	}, {
		name : 'isForceGarnRefund',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Yes" : "No";
		}
	}, {
		name : 'isRefundOriginalHF',
		type : 'int',
		convert : function(value) {
			return value == 1 ? "Yes" : "No";
		}
	}, {
		name : 'isErrored',
		type : 'int'
	}, {
		name : 'payrollSourceId',
		type : 'int'
	},{
		name : 'paidGross',
		type : 'float'
	}, {
		name : 'timecardPayrollSource',
		type : 'string'
	}, {
		name : 'clientEmployeeAlternateID',
		type : 'int'
	}, {
		name : 'isTimecardWarnings',
		type : 'int',
	}, {
        name : 'errorsCount',
        type : 'int',
    }, {
        name : 'warningsCount',
        type : 'int',
    }]
});