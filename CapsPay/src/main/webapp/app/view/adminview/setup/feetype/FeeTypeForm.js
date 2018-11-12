/**
 * Admin's setup - FeeType form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.feetype.FeeTypeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'Ext.ux.form.ItemSelector'],
	xtype : 'setup-feetypeform',
	bodyPadding : '5 0 5 10',
	scrollable : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [{
		xtype : 'form',
		reference : 'feeTypesForm',
		items : [
		/* hidden field is used to save the form */
		{
			xtype : 'customtextfield',
			fieldLabel : 'Fee Type Id',
			hidden : true,
			reference : 'feeTypeId',
			name : 'feeTypeId',
			anchor : '70%'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'UpdateCount',
			hidden : true,
			name : 'updateCount',
			anchor : '70%'
		},
		/* eof the hidden field */
		{
			xtype : 'container',
			layout : 'column',
			items : [{
				columnWidth : 0.4,
				xtype : 'container',
				layout : {
					type : 'vbox',
					pack : 'start',
					align : 'stretch'
				},
				defaults : {
					labelWidth : 170,
					width : '100%'
				},
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'Fee Type',
					maxWidth : 300,
					maxLength : 20,
					allowBlank : false,
					reference : 'feeType',
					name : 'feeType'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Description',
					maxWidth : 480,
					maxLength : 40,
					allowBlank : false,
					name : 'description'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Contract',
					maxWidth : 480,
					bind : {
						store : '{contractList}'
					},
					listConfig : {
						minWidth : 350
					},
					valueField : 'contractId',
					displayField : 'contractName',
					queryMode : 'local',
					name : 'contractId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Acct Code',
					maxWidth : 480,
					bind : {
						store : '{revenueGlAccountList}'
					},
					listConfig : {
						minWidth : 350
					},
					valueField : 'glAccountId',
					displayField : 'glAccountName',
					queryMode : 'local',
					reference : 'glAccountCmb',
					name : 'accountId'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Rate',
					maxWidth : 300,
					maxLength : 16,
					maxValue : 99999999,
					decimalPrecision : 6,
					minValue : 0,
					name : 'rate'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Only For Union',
					maxWidth : 300,
					bind : {
						store : '{onlyForUnionList}'
					},
					valueField : 'unionLocalId',
					displayField : 'unionId',
					queryMode : 'local',
					name : 'unionLocalId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Rate Type',
					maxWidth : 300,
					bind : {
						store : '{rateTypeList}'
					},
					allowBlank : false,
					forceSelection : true,
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					name : 'rateType'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Overhead Type',
					maxWidth : 480,
					bind : {
						store : '{overheadTypeList}'
					},
					valueField : 'overheadTypeId',
					displayField : 'description',
					queryMode : 'local',
					allowBlank : false,
					forceSelection : true,
					reference : 'overheadTypeCmb',
					name : 'overheadTypeId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'CostCode Overhead Type',
					maxWidth : 480,
					bind : {
						store : '{costCodeOverheadTypeList}'
					},
					valueField : 'overheadTypeId',
					displayField : 'description',
					queryMode : 'local',
					allowBlank : false,
					forceSelection : true,
					reference : 'costCodeOverheadTypeCmb',
					name : 'costCodeOverheadTypeId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'UploadFiles Overhead Type',
					maxWidth : 480,
					bind : {
						store : '{uploadFilesOverheadTypeList}'
					},
					valueField : 'overheadTypeId',
					displayField : 'description',
					queryMode : 'local',
					allowBlank : false,
					forceSelection : true,
					reference : 'uploadFilesOverheadTypeCmb',
					name : 'uploadFilesOverheadTypeId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Status',
					maxWidth : 300,
					bind : {
						store : '{statusList}'
					},
					valueField : 'id',
					displayField : 'value',
					value : 'A',
					queryMode : 'local',
					allowBlank : false,
					forceSelection : true,
					name : 'status'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Employee Type',
					maxWidth : 300,
					bind : {
						store : '{employeeTypeList}'
					},
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					name : 'employeeType'
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Based on WComp Type',
					inputValue : 1,
					uncheckedValue : 0,
					reference : 'cbBasedOnWcomp',
					name : 'isBasedOnWorkersCompensationType',
					listeners : {
						change : 'isBasedOnWorkersCompensationTypeChecked'
					}
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					fieldLabel : 'Exclude?',
					labelWidth : 170,
					hidden : true,
					reference : 'isExcludeWorkersCompensationTypeCb',
					name : 'isExcludeWorkersCompensationType'
				}, {
					xtype : 'form',
					reference : 'feeTypeWCompForm',
					maxWidth : 430,
					height : 200,
					hidden : true,
					items : [{
						xtype : 'customtextfield',
						fieldLabel : 'Fee WComp Id',
						hidden : true,
						reference : 'txtFeeWorkersCompensationId',
						name : 'feeWorkersCompensationId'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Fee Type Id',
						hidden : true,
						name : 'feeTypeId'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount'
					}, {
						xtype : 'itemselector',
						submitValue : false,
						id : 'feetype-itemSelector',
						reference : 'workersCompensationType',
						border : false,
						scrollable : true,
						height : 180,
						buttons : ['add', 'remove'],
						store : {
							model : 'CapsPay.model.system.WcType',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'wcTypeController/getWcTypeComboListByContractType',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						displayField : 'workersCompensationType',
						valueField : 'workersCompensationType',
						name : 'workersCompensationType',
						msgTarget : 'side',
						fromTitle : 'Unselected WComp Type',
						toTitle : 'Selected WComp Type'
					}]
				}, {
					xtype : 'displayfield',
					height : 8,
					visible : false,
					bind : {
						hidden : '{cbBasedOnWcomp.checked}'
					}
				}, {
					xtype : 'container',
					layout : 'hbox',
					padding : '5 5 0 0',
					items : [{
						xtype : 'displayfield',
						labelWidth : 170,
						fieldLabel : 'Last updated By'
					}, {
						xtype : 'displayfield',
						name : 'userId'
					}, {
						xtype : 'displayfield',
						labelSeparator : '',
						margin : '0 0 0 10',
						labelWidth : 15,
						fieldLabel : ' @ '
					}, {
						xtype : 'displayfield',
						margin : '0 0 0 10',
						name : 'updateDatetime'
					}]
				}]
			}, {
				columnWidth : 0.6,
				xtype : 'container',
				layout : {
					type : 'vbox',
					pack : 'start',
					align : 'stretch'
				},
				border : false,
				bodyPadding : '0 0 0 10',
				items : [{
					xtype : 'container',
					margin : '0 0 5 0',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						labelWidth : 160,
						maxWidth : 200,
						inputValue : 1,
						width : '50%',
						uncheckedValue : 0
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Calc on taxable gross',
						name : 'isCalculateOnTaxableGross'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Calc on non-tax gross',
						name : 'isCalculateOnNonTaxableGross'
					}]
				}, {
					xtype : 'container',
					margin : '0 0 5 0',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						labelWidth : 160,
						maxWidth : 200,
						inputValue : 1,
						width : '50%',
						uncheckedValue : 0
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Calc on taxable expenses',
						name : 'isCalculateOnTaxableExpenses'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Calc on non-tax Expenses',
						name : 'isCalculateOnNonTaxableExpenses'
					}]
				}, {
					xtype : 'container',
					margin : '0 0 5 0',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						labelWidth : 160,
						maxWidth : 200,
						inputValue : 1,
						width : '50%',
						uncheckedValue : 0
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Calc on WComp',
						name : 'isCalculateOnWorkersCompensation'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Calc on Inv Total',
						name : 'isCalculateOnInvoiceTotal'
					}]
				}, {
					xtype : 'container',
					margin : '0 0 5 0',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						labelWidth : 160,
						maxWidth : 200,
						inputValue : 1,
						width : '50%',
						uncheckedValue : 0
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Calc on Taxes',
						name : 'isCalculateOnTaxes'
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Calc on Fringes',
						name : 'isCalculateOnFringes'
					}]
				}, {
					xtype : 'checkbox',
					fieldLabel : 'Allow for Batch',
					maxWidth : 200,
					labelWidth : 160,
					inputValue : 1,
					width : '50%',
					uncheckedValue : 0,
					name : 'isAllowForBatch'
				}, {
					xtype : 'fieldcontainer',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						labelWidth : 150,
						maxWidth : 130,
						inputValue : 1,
						width : '50%',
						uncheckedValue : 0

					},
					fieldLabel : 'Not Before Client Payroll',
					labelWidth : 160,
					labelStyle : 'vertical-align:bottom',
					items : [{
						xtype : 'numberfield',
						fieldLabel : 'Payroll Weeks',
						allowDecimals : false,
						hideTrigger : true,
						keyNavEnabled : false,
						mouseWheelEnabled : false,
						labelAlign : 'top',
						labelSeparator : '',
						maxLength : 4,
						name : 'notBeforeClientPayrollWeeks'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Total Payroll Gross',
						decimalPrecision : 2,
						margin : '0 0 0 10',
						labelAlign : 'top',
						maxLength : 16,
						maxValue : 9999999,
						labelSeparator : '',
						name : 'notBeforeClientTotalGross'
					}, {
						xtype : 'datefield',
						maxWidth : 120,
						format : Helper.getDefaultDateFormat(),
						margin : '0 0 0 10',
						fieldLabel : 'Not Before Pay Date',
						labelAlign : 'top',
						labelSeparator : '',
						name : 'notBeforePayDate'
					}]
				}, {
					xtype : 'fieldcontainer',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						labelWidth : 160,
						maxWidth : 160,
						inputValue : 1,
						width : '50%',
						uncheckedValue : 0
					},
					items : [{
						xtype : 'displayfield',
						maxWidth : 170,
						fieldLabel : '',
						style : 'visibility:hidden'
					}, {
						xtype : 'displayfield',
						maxWidth : 130,
						labelSeparator : '',
						fieldLabel : 'Min'
					}, {
						xtype : 'displayfield',
						maxWidth : 130,
						margin : '0 0 0 10',
						labelSeparator : '',
						fieldLabel : 'Cap'
					}]
				}, {
					xtype : 'fieldcontainer',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						maxWidth : 130,
						inputValue : 1,
						width : '50%',
						uncheckedValue : 0
					},
					fieldLabel : 'Person Invoice Amt',
					labelWidth : 160,
					items : [{
						xtype : 'customnumberfield',
						decimalPrecision : 2,
						maxLength : 16,
						maxValue : 9999999,
						name : 'minPersonInvoiceAmount'
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 10',
						decimalPrecision : 2,
						maxLength : 16,
						maxValue : 9999999,
						name : 'capPersonInvoiceAmount'
					}]
				}, {
					xtype : 'fieldcontainer',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						maxWidth : 130,
						inputValue : 1,
						width : '50%',
						uncheckedValue : 0
					},
					fieldLabel : 'Person Day Invoice Amt',
					labelWidth : 160,
					style : {
						verticalAlign : 'bottom'
					},
					items : [{
						xtype : 'customnumberfield',
						decimalPrecision : 2,
						maxLength : 16,
						maxValue : 9999999,
						name : 'minPersonDayInvoiceAmount'
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 10',
						decimalPrecision : 2,
						maxLength : 16,
						maxValue : 9999999,
						name : 'capPersonDayInvoiceAmount'
					}]
				}, {
					xtype : 'fieldcontainer',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						maxWidth : 130,
						inputValue : 1,
						width : '50%',
						uncheckedValue : 0
					},
					fieldLabel : 'Person Period Invoice Amt',
					labelWidth : 160,
					items : [{
						xtype : 'customnumberfield',
						decimalPrecision : 2,
						maxLength : 16,
						maxValue : 9999999,
						name : 'minPersonPeriodInvoiceAmount'
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 10',
						decimalPrecision : 2,
						maxLength : 16,
						maxValue : 9999999,
						name : 'capPersonPeriodInvoiceAmount'
					}]
				}, {
					xtype : 'fieldcontainer',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						maxWidth : 130,
						inputValue : 1,
						width : '50%',
						uncheckedValue : 0
					},
					fieldLabel : 'Total Person YTD Amt',
					labelWidth : 160,
					items : [{
						xtype : 'displayfield',
						style : 'visibility:hidden;'
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 10',
						decimalPrecision : 2,
						maxLength : 16,
						maxValue : 9999999,
						name : 'capPersonYTDAmount'
					}]
				}, {
					xtype : 'fieldcontainer',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						maxWidth : 130,
						inputValue : 1,
						width : '50%',
						uncheckedValue : 0
					},
					fieldLabel : 'Total Invoice Amt',
					labelWidth : 160,
					items : [{
						xtype : 'customnumberfield',
						decimalPrecision : 2,
						maxLength : 16,
						maxValue : 9999999,
						name : 'minInvoiceAmount'
					}, {
						xtype : 'customnumberfield',
						margin : '0 0 0 10',
						decimalPrecision : 2,
						maxLength : 16,
						maxValue : 9999999,
						name : 'capTotalInvoiceAmount'
					}]
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'GL Debit Acct (SW)',
					labelWidth : 160,
					maxWidth : 435,
					bind : {
						store : '{debitGlAccountList}'
					},
					valueField : 'glAccountId',
					displayField : 'glAccountName',
					queryMode : 'local',
					name : 'debitGLAccountId'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'GL Credit Acct (SW)',
					labelWidth : 160,
					maxWidth : 435,
					bind : {
						store : '{creditGlAccountList}'
					},
					valueField : 'glAccountId',
					displayField : 'glAccountName',
					queryMode : 'local',
					name : 'creditGLAccountId'
				}, {

					xtype : 'fieldcontainer',
					layout : 'hbox',
					anchor : '100%',
					defaults : {
						labelWidth : 150,
						maxWidth : 130,
						width : '50%'
					},
					items : [{
						fieldLabel : 'Blank',
						style : 'visibility : hidden;',
						labelWidth : 160,
						maxWidth : 150,
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'CAPS % (SW)',
						decimalPrecision : 2,
						margin : '0 0 0 15',
						labelAlign : 'top',
						maxLength : 16,
						maxValue : 9999999,
						labelSeparator : '',
						name : 'capsSWRate'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'PAI % (SW)',
						decimalPrecision : 2,
						margin : '0 0 0 10',
						labelAlign : 'top',
						maxLength : 16,
						maxValue : 9999999,
						labelSeparator : '',
						name : 'paiSWRate'
					}]
				}]
			}]
		}]
	}]
});