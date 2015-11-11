/**
 * Eor - Bank Account detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.bankaccount.BankAccount', {
	extend : 'Ext.container.Container',
	xtype : 'eor-bankaccount',
	title : 'Bank Account',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.adminview.eor.bankaccount.BankAccountModel',
			'CapsPay.view.adminview.eor.bankaccount.BankAccountController',
			'CapsPay.view.adminview.eor.bankaccount.BankAccountForm' ],
	controller : 'eor-bankaccount-viewctrl',
	viewModel : {
		type : 'eor-bankaccount-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'bankAccountGrid',
	formReference : 'bankAccountForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		//this model  name property is used to add  column level filter based upon model data type
		modelName : 'CapsPay.model.eor.BankAccount',
		reference : 'bankAccountGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'IdBank',
			minWidth : 100,
			hidden : true,
			dataIndex : 'bankAccountId'
		}, {
			text : 'Is Share',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isShare'
		}, {
			text : 'Bank No',
			minWidth : 100,
			dataIndex : 'bankAccountNumber'
		}, {
			text : 'Disbursement Type',
			minWidth : 150,
			dataIndex : 'disbursementType'
		}, {
			text : 'Bank Name',
			minWidth : 300,
			flex : 1,
			dataIndex : 'bankName'
		}, {
			text : 'Description',
			minWidth : 300,
			flex : 1,
			dataIndex : 'accountDescription'
		}, {
			text : 'Acct Type',
			minWidth : 100,
			hidden : true,
			dataIndex : 'accountType'
		}, {
			text : 'Bank Account',
			minWidth : 200,
			dataIndex : 'bankAccountNumber'
		}, {
			text : 'Bank Route',
			minWidth : 200,
			dataIndex : 'bankRouteNumber'
		}, {
			text : 'Branch No',
			minWidth : 100,
			hidden : true,
			dataIndex : 'branchNumber'
		}, {
			text : 'Ach Route',
			minWidth : 150,
			hidden : true,
			dataIndex : 'directDepositingRouteNumber'
		}, {
			text : 'Country',
			minWidth : 150,
			dataIndex : 'country'
		}, {
			text : 'State',
			minWidth : 150,
			dataIndex : 'state'
		}, {
			text : 'City',
			minWidth : 100,
			dataIndex : 'city'
		}, {
			text : 'Gl Acc',
			minWidth : 150,
			hidden : true,
			dataIndex : 'glAccount'
		}, {
			text : 'Currency Code',
			minWidth : 150,
			hidden : true,
			dataIndex : 'currencyCode'
		}, {
			text : 'Signature',
			minWidth : 100,
			hidden : true,
			dataIndex : 'bankSignature'
		}, {
			text : 'Positive Pay Format',
			minWidth : 150,
			hidden : true,
			dataIndex : 'positivePayFormat'
		}, {
			text : 'Export Dir Ap',
			minWidth : 150,
			hidden : true,
			dataIndex : 'apPositivePayDirectory'
		}, {
			text : 'Export Dir Pr',
			minWidth : 100,
			hidden : true,
			dataIndex : 'prPositivePayDirectory'
		},
		/*{
			text : 'File Name',
			minWidth : 100,
			hidden : true,
			dataIndex : 'positivePayPrefix'
		}, */
		{
			text : 'Next Batch',
			minWidth : 100,
			hidden : true,
			dataIndex : 'nextPositivePayBatch'
		}, {
			text : 'Is Ach Offset',
			minWidth : 100,
			hidden : true,
			dataIndex : 'includeOffsetDebitInDirectDepositFile'
		}, {
			text : 'Is Ach Zero Debit',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isUseZeroDebitInDirectDeposit'
		}, {
			text : 'Is Auto Dep No',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isUseSystemGeneratedDepositNumber'
		}, {
			text : 'Ach Dir',
			minWidth : 100,
			hidden : true,
			dataIndex : 'directDepositDirectory'
		}, {
			text : 'Next Trs No',
			minWidth : 100,
			hidden : true,
			dataIndex : 'nextDepositNumber'
		}, {
			text : 'Next Computerwritten Check #',
			minWidth : 100,
			hidden : true,
			dataIndex : 'nextComputerWrittenCheckNumber'
		}, {
			text : 'Next Handrwritten Check #',
			minWidth : 100,
			hidden : true,
			dataIndex : 'nextHandWrittenCheckNumber'
		}, {
			text : 'Is Use Ap',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isAccountPayable'
		}, {
			text : 'Is Use pr',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isPayroll'
		}, {
			text : 'Is Use Ar So',
			minWidth : 100,
			hidden : true,
			dataIndex : 'isSalesOrderAndReceivables'
		}, {
			text : 'Max Comp',
			minWidth : 100,
			hidden : true,
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'maxComputerWrittenCheck'
		}, {
			text : 'Max Hand',
			minWidth : 100,
			hidden : true,
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'maxHandWrittenCheck'
		}, {
			text : 'IdEor',
			minWidth : 100,
			hidden : true,
			dataIndex : 'eorId'
		}, {
			text : 'Zip',
			minWidth : 100,
			hidden : true,
			dataIndex : 'zip'
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Update User',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateUser'
		}, {
			text : 'Update DateTime',
			minWidth : 150,
			hidden : true,
			dataIndex : 'updateDatetime',
			flex : 1
		}

		],
		region : 'center',
		bind : {
			store : '{bankAccountList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'eor-bankaccountform',
		url : 'bankAccountController/saveOrUpdateBankAccount',
		region : 'south',
		flex : 5,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'AaBankAccount',
		isClearBtn : false,
		isSaveBtn : false,
		isDeleteBtn :false,
		reference : 'bankAccountForm'
	}

	]
});