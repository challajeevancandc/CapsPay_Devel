/**
 * Eor-Bank Account model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.BankAccount', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'isShare'
			},
			{
				name : 'bankNumber'
			},
			{
				name : 'disbursementType'
			},
			{
				name : 'bankName'
			},
			{
				name : 'AccountDescription'
			},
			{
				name : 'accountType'
			},
			{
				name : 'bankAccountNumber'
			},
			{
				name : 'bankRouteNumber'
			},
			{
				name : 'branchNumber'
			},
			{
				name : 'directDepositingRouteNumber'
			},
			{
				name : 'city'
			},
			{
				name : 'state'
			},
			{
				name : 'zip'
			},
			{
				name : 'iso'
			},
			{
				name : 'glAccount'
			},
			{
				name : 'currencyCode'
			},
			{
				name : 'bankSignature'
			},
			{
				name : 'positivePayFormat'
			},
			{
				name : 'apPositivePayDir'
			},
			{
				name : 'prPositivePayDir'
			},
			{
				name : 'positivePayPrefix'
			},
			{
				name : 'nextPositivePayBatch'
			},
			{
				name : 'includeOffsetDebitInDirectDepositFile'
			},
			{
				name : 'isUseZeroDebitInDirectDeposit'
			},
			{
				name : 'isUseSystemGeneratedDepositNumber'
			},
			{
				name : 'directDepositDir'
			},
			{
				name : 'nextDepositNumber'
			},
			{
				name : 'nextComputerWrittenCheckNumber'
			},
			{
				name : 'nextHandWrittenCheckNumber'
			},
			{
				name : 'isAccountPayable'
			},
			{
				name : 'isPayroll'
			},
			{
				name : 'isSalesOrderAndReceivables'
			},
			{
				name : 'maxComputerWrittenCheck'
			},
			{
				name : 'maxHandWrittenCheck'
			},
			{
				name : 'idEor'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount'
			}, {
				name : 'updateUser'
			} ]
});