/**
 * Batch - BatchFee form view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchfee.BatchFeeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'batch-batchfeeform',
	bodyPadding : '10 15 10 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		anchor : '100%'
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'BatchFeeId',
		hidden : true,
		name : 'batchFeeId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'container',
		layout : 'column',
		items : [{
			columnWidth : 0.5,
			maxWidth : 700,
			xtype : 'container',
			layout : 'vbox',
			items : [{
				xtype : 'container',
				width : '100%',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				items : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Fee Type',
					reference : 'feeTypeCombo',
					bind : {
						store : '{feeTypeComboList}'
					},
					width : 450,
					allowBlank : false,
					forceSelection : true,
					valueField : 'feeTypeId',
					displayField : 'description',
					queryMode : 'local',
					name : 'feeTypeId',
					listeners : {
						change : 'onBatchFeeTypeComboSelect'
					},
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Rate',
					margin : '0 0 0 10',
					labelWidth : 50,
					width : 150,
					value : '',
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					allowNegative : false,
					allowDecimals : true,
					decimalSeparator : '.',
					decimalPrecision : 4,
					name : 'rate',
					reference : 'txtRate',
					maxValue : 9999999,
					maxLength : 16
				}]
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Flat Fee for Batch',
				width : '90%',
				labelWidth : 120,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isFlatFeeForBatch'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Default',
				width : '90%',
				labelWidth : 120,
				checked : true,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isDefault',
				reference : 'defaultCheckBoxField'
			},{
				xtype : 'checkbox',
				fieldLabel : 'Tech Fee',
				width : '90%',
				labelWidth : 120,
				checked : false,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isTechFee',
				reference : 'isTechFee'
			},{
					xtype : 'customnumberfield',
					fieldLabel : 'Tech Fee Rate',
					width : '50%',
					labelWidth : 90,
					inputValue : 1,
					uncheckedValue : 0,
					decimalPrecision : 6,
					maxValue : 99999999,
					value : '',
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					allowNegative : false,
					allowDecimals : true,
					allowBlank : false,
					reference : 'techFeeRate',
					name : 'techFeeRate',
					bind : {
					disabled : '{!isTechFee.checked}'
					}
				 
			},{
				xtype : 'fieldcontainer',
				reference : 'trackingKeysFieldSet1',
				width : '100%',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelAlign : 'top',
					labelSeparator : '',
					width : '20%',
					hidden : false
				},
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'Tk1 Val',
					reference : 'tk1Name',
					maxWidth : 150,
					maxLength : 20,
					name : 'tk1Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk2 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk2Name',
					name : 'tk2Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk3 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk3Name',
					name : 'tk3Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk4 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk4Name',
					name : 'tk4Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk5 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk5Name',
					flex : 1,
					name : 'tk5Value'
				}]
			}, {
				xtype : 'fieldcontainer',
				reference : 'trackingKeysFieldSet2',
				width : '100%',
				layout : {
					type : 'hbox',
					align : 'stretch',
					pack : 'start'
				},
				defaults : {
					labelAlign : 'top',
					labelSeparator : '',
					width : '20%',
					hidden : false
				},
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'Tk6 Val',
					maxWidth : 150,
					maxLength : 20,
					reference : 'tk6Name',
					name : 'tk6Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk7 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk7Name',
					name : 'tk7Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk8 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk8Name',
					name : 'tk8Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk9 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk9Name',
					name : 'tk9Value'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Tk10 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					reference : 'tk10Name',
					flex : 1,
					name : 'tk10Value'
				}]
			}]
		},
		// Amount Box
		{
			columnWidth : 0.5,
			maxWidth : 600,
			xtype : 'container',
			margin : '20 10 0 30',
			layout : 'column',
			items : [{
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : ''
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'blank',
					labelStyle : 'visibility:hidden;'
				}, {
					xtype : 'tbspacer',
					width : 100
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Min'
				}, {
					xtype : 'tbspacer',
					width : 20
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Cap'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '10 30 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 180,
					fieldLabel : 'Person Batch Amount'
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'minimumPersonBatchAmount',
					reference : 'minimumPersonBatchAmountNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					value : 0,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel
					// listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxLength : 16,
					maxValue : 9999999
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'capPersonBatchAmount',
					reference : 'capPersonBatchAmountNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel
					// listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxLength : 16,
					maxValue : 9999999
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '10 30 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 180,
					fieldLabel : 'Person Day Batch Amount'
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'minimumPersonDayBatchAmount',
					reference : 'minimumPersonDayBatchAmountNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					value : 0,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel
					// listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxLength : 16,
					maxValue : 9999999
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'capPersonDayBatchAmount',
					reference : 'capPersonDayBatchAmountNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel
					// listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxLength : 16,
					maxValue : 9999999
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '10 30 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 180,
					fieldLabel : 'Person Period Batch Amount'
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'minimumPersonPeriodBatchAmount',
					reference : 'minimumPersonPeriodBatchAmountNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					value : 0,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel
					// listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxLength : 16,
					maxValue : 9999999
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'capPersonPeriodBatchAmount',
					reference : 'capPersonPeriodBatchAmountNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel
					// listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxLength : 16,
					maxValue : 9999999
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin : '10 30 0 0'
				},
				items : [{
					xtype : 'displayfield',
					labelWidth : 180,
					fieldLabel : 'Total Batch Amount'
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'minimumBatchAmount',
					reference : 'minimumBatchAmountNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					value : 0,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel
					// listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxLength : 16,
					maxValue : 9999999
				}, {
					xtype : 'customnumberfield',
					width : 100,
					name : 'capTotalBatchAmount',
					reference : 'capTotalBatchAmountNumberField',
					bind : {
						disabled : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, // prevents negative numbers
					// Remove spinner buttons, and arrow key and mouse wheel
					// listeners
					hideTrigger : true,
					keyNavEnabled : false,
					maxLength : 16,
					maxValue : 9999999
				}]
			}]
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '10 30 0 0',
		items : [{
			xtype : 'displayfield',
			labelWidth : 120,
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

});