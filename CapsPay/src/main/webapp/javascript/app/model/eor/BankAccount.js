/**
 * Eor-Bank Account model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.BankAccount', {
	extend : 'Ext.data.Model',
	idProperty : 'bankAccountId',
	fields : [
			{
				name : 'bankAccountId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'bankAccountNumber',
				type : 'string'
			},
			{
				name : 'disbursementType',
				type : 'string'
			},
			{
				name : 'bankName',
				type : 'string'
			},
			{
				name : 'bankAccountNumber',
				type : 'string'
			},
			{
				name : 'accountDescription',
				type : 'string'
			},
			{
				name : 'bankRouteNumber',
				type : 'string'
			},
			{
				name : 'glAccount',
				type : 'string'
			},
			{
				name : 'accountType',
				type : 'string'
			},
			{
				name : 'currencyCode',
				type : 'string'
			},
			{
				name : 'nextComputerWrittenCheckNumber',
				type : 'int'
			},
			{
				name : 'nextHandWrittenCheckNumber',
				type : 'int'
			},
			{
				name : 'nextDepositNumber',
				type : 'int'
			},
			{
				name : 'isShare',
				type : 'int'
			},
			{
				name : 'branchNumber',
				type : 'int'
			},
			{
				name : 'directDepositingRouteNumber',
				type : 'int'
			},
			{
				name : 'city',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'zip',
				type : 'string'
			},
			{
				name : 'country',
				type : 'string'
			},
			{
				name : 'bankSignature',
				type : 'string'
			},
			{
				name : 'positivePayFormat',
				type : 'string'
			},
			{
				name : 'apPositivePayDirectory',
				type : 'string'
			},
			{
				name : 'prPositivePayDirectory',
				type : 'string'
			},
			/*{
				name : 'positivePayPrefix',
				type : 'int'
			},*/
			{
				name : 'nextPositivePayBatch',
				type : 'int'
			},
			{
				name : 'includeOffsetDebitInDirectDepositFile',
				type : 'int'
			},
			{
				name : 'isUseZeroDebitInDirectDeposit',
				type : 'int'
			},
			{
				name : 'isUseSystemGeneratedDepositNumber',
				type : 'int'
			},
			{
				name : 'directDepositDirectory',
				type : 'string'
			},
			{
				name : 'isAccountPayable',
				type : 'int'
			},
			{
				name : 'isPayroll',
				type : 'int'
			},
			{
				name : 'isSalesOrderAndReceivables',
				type : 'int'
			},
			{
				name : 'maxComputerWrittenCheck',
				type : 'float'
			},
			{
				name : 'maxHandWrittenCheck',
				type : 'float'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'string'
			},
			 {
				name : 'userId',
				type : 'string'
			}]
});