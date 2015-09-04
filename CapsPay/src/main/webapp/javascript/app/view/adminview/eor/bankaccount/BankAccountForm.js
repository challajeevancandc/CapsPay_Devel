/**
 * Eor - Bank Account form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.bankaccount.BankAccountForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'eor-bankaccountform',
	autoScroll : true,
	bodyPadding : 10,

	layout : {
		type : 'anchor'
	},
	defaults : {
		xtype : 'customtextfield',
		anchor : '100%',
		labelWidth : 200,
		maxWidth : 900
	},
	fieldDefaults :{
		labelSeparator : ''
	},
	items : [
	/*
	 * hidden field is used to save the form details
	 */
	{
		hidden : true,
		fieldLabel : 'IdBank',
		name : 'id'
	}, {
		hidden : true,
		fieldLabel : 'UpdateCount',
		name : 'updateCount'
	},
	/* end of hidden field */
	{
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			pack : 'start'
		},
		defaults : {
			xtype : 'customtextfield',
			labelWidth : 200
		},
		items : [ {
			fieldLabel : 'Bank #',
			name : 'bankNumber',
			maxLength : 20,
			maxWidth : 280,
			//flex : 1
		}, {
			fieldLabel : 'Bank Name',
			name : 'bankName',
			labelWidth : 80,
			maxWidth : 240,
			margin : '0 0 0 10',
			maxLength : 45,
			flex : 1
		}, {
			xtype : 'displayfield',
			fieldLabel : 'This Account is used for  ',
			name : 'disbursementType',
			margin : '0 0 0 10'//,
			//flex : 1
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			align : 'stretch',
			pack : 'start'
		},
		defaults : {
			xtype : 'customtextfield',
			labelWidth : 200
		},
		items : [ {
			fieldLabel : 'Account Description',
			name : 'AccountDescription',
			maxLength : 35,
			maxWidth : 530,
			flex : 1
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			valueField : 'type',
			displayField : 'name',
			queryMode : 'local',
			bind : {
				store : '{accountTypeList}'
			},
			fieldLabel : 'Account Type',
			name : 'accountType',
			margin : '0 0 0 10',
			labelWidth : 100,
			maxWidth : 200,
			forceSelection : true
		} ]
	}, {
		fieldLabel : 'Account #',
		maxLength : 40,
		maxWidth : 530,
		name : 'bankAccountNumber'
	}, {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			//align : 'stretch',
			pack : 'start'
		},
		defaults : {
			xtype : 'customtextfield',
			labelWidth : 200
		},
		items : [ {
			fieldLabel : 'Bank Routing #',
			name : 'bankRouteNumber',
			maxWidth : 280,
			maxLength : 9,
			//flex : 1
			allowBlank : false
		}, {
			fieldLabel : 'Branch #',
			name : 'branchNumber',
			margin : '0 0 0 10',
			labelWidth : 80,
			maxWidth : 240,
			allowBlank : false,
			maxLength : 4,
			flex : 1
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			//align : 'stretch',
			pack : 'start'
		},
		defaults : {
			xtype : 'customtextfield',
			labelWidth : 200//,
			//width : '25%'
		},
		items : [ {
			fieldLabel : 'Direct Deposit Routing #',
			name : 'bankRouteNumber',
			maxLength : 9,
			maxWidth : 280,
			allowBlank : false//,
			//flex : 1,
		}, {
			fieldLabel : 'Bank City',
			name : 'city',
			margin : '0 0 0 10',
			labelWidth : 80,
			maxWidth : 240,
			allowBlank : false,
			maxLength : 20,
			flex : 1
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			labelWidth : 100,
			maxWidth : 200,
			bind : {
				store : '{stateList}'
			},
			listConfig : {
				minWidth : 250
			},
			fieldLabel : 'Bank State',
			reference : 'cmbState',
			name : 'state',
			margin : '0 0 0 10',
			allowBlank : false,
			forceSelection : true
		}, {
			fieldLabel : 'Zip',
			reference : 'txtZip',
			name : 'zip',
			margin : '0 0 0 10',
			maxWidth : 100,
			labelWidth : 20,
			allowBlank : false,
			maxLength : 10
		},
		{
			fieldLabel : 'Country',
			reference : 'txtCountry',
			name : 'country',
			hidden : true,
			margin : '0 0 0 10',
			maxWidth : 100,
			labelWidth : 20,
			value : 'USA',
			maxLength : 10
		}]
	}, {
		fieldLabel : 'GL Account ID',
		maxLength : 30,
		maxWidth : 530,
		name : 'glAccount'
	}, {
		fieldLabel : 'Currency Code',
		maxLength : 3,
		maxWidth : 300,
		name : 'currencyCode'
	}, {
		fieldLabel : 'Bank Signature',
		maxLength : 50,
		maxWidth : 530,
		allowBlank : false,
		name : 'bankSignature'
	}, {
		fieldLabel : 'Positive Pay Format',
		maxLength : 20,
		maxWidth : 530,
		allowBlank : false,
		name : 'positivePayFormat'
	}, {
		fieldLabel : 'AP Positive Pay Directory',
		maxLength : 200,
		maxWidth : 810,
		allowBlank : false,
		name : 'apPositivePayDir'
	}, {
		fieldLabel : 'PR Positive Pay Directory',
		maxLength : 200,
		maxWidth : 810,
		allowBlank : false,
		name : 'prPositivePayDir'
	}, {
		fieldLabel : 'Positive Pay Prefix',
		maxLength : 50,
		maxWidth : 530,
		allowBlank : false,
		name : 'positivePayPrefix'
	}, {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			//align : 'stretch',
			pack : 'start'
		},
		defaults : {
			labelWidth : 200
		},
		items : [ {
			xtype : 'numberfield',
			allowDecimals : false,
			minValue : 0, // prevents negative numbers
			// Remove spinner buttons, and arrow key and mouse wheel listeners
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			fieldLabel : 'Next Positive Pay Batch',
			name : 'nextPositivePayBatch',
			maxLength : 9,
			maxWidth : 300//,
			//flex : 1
		}, {
			xtype : 'checkbox',
			boxLabel : 'Include Offset Debit in Direct Deposit File',
			name : 'includeOffsetDebitInDirectDepositFile',
			margin : '0 0 0 10'//,
			//flex : 1
		}, {
			xtype : 'checkbox',
			boxLabel : 'Use Zero Debit in Direct Deposit File',
			name : 'isUseZeroDebitInDirectDeposit',
			margin : '0 0 0 10'//,
			//flex : 1
		} ]
	}, {
		fieldLabel : 'Direct Deposit Directory',
		maxWidth : 530,
		maxLength : 200,
		allowBlank : false,
		name : 'directDepositDir'
	}, {
		xtype : 'container',
		width : '100%',
		layout : {
			type : 'column'
		},

		items : [ {
			columnWidth : 0.5,
			maxWidth :300,
			xtype : 'container',
			layout : 'anchor',
			defaults : {
				labelWidth : 200,
				anchor : '100%'
			},
			items : [ {
				xtype : 'checkbox',
				fieldLabel : 'Use System-Generated Deposit #',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isUseSystemGeneratedDepositNumber'
			},

			{
				xtype : 'label',
				text : 'blank',
				style : 'visibility:hidden;'
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Next Deposit #',
				minValue : 0, // prevents negative numbers
				// Remove spinner buttons, and arrow key and mouse wheel
				// listeners
				hideTrigger : true,
				keyNavEnabled : false,
				mouseWheelEnabled : false,
				allowDecimals : false,
				name : 'nextDepositNumber',
				maxLength : 15
			} ]
		}, {
			// columnWidth : 0.3,
			width : 230,
			xtype : 'container',
			layout : 'anchor',
			defaults : {
				labelWidth : 150,
				inputValue : 1,
				uncheckedValue : 0,
				anchor : '100%',
				margin : '0 0 0 10'
			},
			items : [ {
				xtype : 'checkbox',
				boxLabel : 'Account Payable',
				name : 'isAccountPayable'
			},

			{
				xtype : 'checkbox',
				boxLabel : 'Payroll',
				name : 'isPayroll'
			}, {
				xtype : 'checkbox',
				boxLabel : 'Sales Order and Receivables',
				name : 'isSalesOrderAndReceivables'
			} ]
		}, {
			columnWidth : 0.5,
			xtype : 'container',
			layout : 'anchor',
			defaults : {
				xtype : 'customnumberfield',
				labelWidth : 150,
				decimalPrecision : 2,
				maxValue : 9999999,
				minValue : 0,
				anchor : '100%',
				maxLength : 18
			},
			items : [ {
				fieldLabel : 'Max Computer Check',
				maxWidth : 280,
				allowBlank : false,
				name : 'maxComputerWrittenCheck'
			},
			{
				xtype : 'label',
				text : 'blank',
				maxWidth : 280,
				style : 'visibility:hidden;'
			}, {
				fieldLabel : 'Max Handwritten Check',
				maxWidth : 280,
				name : 'maxHandWrittenCheck'
			} ]
		} ]
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Next Computer Check #',
		maxWidth : 530,
		allowDecimals : false,
		minValue : 0, // prevents negative numbers
		// Remove spinner buttons, and arrow key and mouse wheel listeners
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		allowBlank : false,
		name : 'nextComputerWrittenCheckNumber',
		maxLength : 15
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Next Handwritten Check #',
		allowDecimals : false,
		maxWidth : 530,
		minValue : 0, // prevents negative numbers
		// Remove spinner buttons, and arrow key and mouse wheel listeners
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		name : 'nextHandWrittenCheckNumber',
		maxLength : 15
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		defualts:{
			labelSeparator : '',
		},
		items : [ {
			xtype : 'displayfield',
			labelWidth : 200,
			fieldLabel : 'Last updated By'
		},{
			xtype : 'displayfield',
			name : 'updateUser'
		},  {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		} ]
	} ]

});