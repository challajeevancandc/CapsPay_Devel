Ext.define('CapsPay.model.eor.EorTaxes', {
	extend : 'Ext.data.Model',
	idProperty : 'eorTaxId',
	fields : [
			{
				name : 'timecardHeaderId',
				type  : 'int'
			},
			{
				name : 'taxTypeId',
				type  : 'int'
			},
			{
				name : 'timecardHeaderVoidId',
				type  : 'int'
			},
			{
				name : 'isEmployeeTax', 
				type  : 'int'
			},
			{
				name : 'country',
				type  : 'string'
			},
			{
				name : 'state',
				type  : 'string'
			},
			{
				name : 'amount',
				type  : 'float'
			},
			{
				name : 'amountCalculatedOn',
				type  : 'float'
			},
			{
				name : 'taxableAmount',
				type  : 'float'
			},
			{
				name : 'changedAmount',
				type  : 'float'
			},
			{
				name : 'geoCode',
				type  : 'string'
			},
			{
				name : 'payYearMonth',
				type  : 'int'
			},
			{
				name : 'originalPayYearMonth',
				type  : 'int'
			},
			{
				name : 'deleted',
				type  : 'int'
			},
	        {
				name : 'updateCount',
				type  : 'int'
			}, 
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},/*{
				name : 'createDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
				}
			},*/
			{
				name : 'updateUser',
				type  : 'int'
			},
			{
				name : 'userId',
				type  : 'string'
			},
			{
				name : 'invoiceGroupId',
				type  : 'int'
			},
			{
				name : 'eorEmployeeId',
				type  : 'int'
			},
			{
				name : 'payDate',
				type  : 'string'
			},
			{
				name : 'ssn',
				type  : 'string'
			},
			{
				name : 'eorLoanOutCorpId',
				type  : 'int'
			},{
				name : 'lastName',
				type  : 'string'
			},{
				name : 'firstName',
				type  : 'string'
			},{
				name : 'middleInitial',
				type  : 'string'
			},{
				name : 'netAmount',
				type  : 'float'
			},{
				name : 'recoupAmount',
				type  : 'float'
			},{
				name : 'eorEmployeeDeductionId',
				type  : 'int'
			},{
				name : 'timecardDeductionId',
				type  : 'int'
			},{
				name : 'taxType',
				type  : 'string'
			},{
				name : 'description',
				type  : 'string'
			},{
				name : 'symmetryId',
				type  : 'int'
			},{
				name : 'overheadType',
				type  : 'string'
			},{
				name : 'isEmployer',
				type  : 'int'
			},{
				name : 'isFederal',
				type  : 'int'
			},{
				name : 'isState',
				type  : 'int'
			},{
				name : 'isLocal',
				type  : 'int'
			},{
				name : 'corpName',
				type  : 'string'
			},{
				name : 'federalId',
				type  : 'int'
			},{
				name : 'isOkToUpdate',
				type  : 'int'
			},{
				name : 'isAdjustmentBatch',
				type  : 'int'
			},{
				name : 'paySheetId',
				type  : 'int'
			}]
});