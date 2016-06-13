/**
 * Batch - Batch Deduction form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.batchdeductions.BatchDeductionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'batch-batchdeductionform',
	bodyPadding : '10 20 10 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 100
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'BatchDeduction Id',
		hidden : true,
		name : 'batchDeductionId',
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
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Deduction Type',
			listConfig : {
				minWidth : 400
			},
			bind : {
				store : '{deductionTypeComboList}'
			},
			valueField : 'deductionTypeId',
			displayField : 'deductionTypeDescription',
			queryMode : 'local',
			allowBlank : false,
			width : '50%',
			margin : '5 0 0 0',
			maxWidth : 400,
			reference : 'deductionTypeCmb',
			name : 'deductionTypeId',
			listeners : {
				select : 'onDeductionTypeSelect'
			}
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Description',
			cls : 'displayfieldCls',
			labelWidth : 130,
			margin : '0 0 0 20',
			reference : 'descriptionDisplayField',
			name : 'description'
		} ]
	}, {
		xtype : 'datefield',
		fieldLabel : 'Deduction Date',
		anchor : '100%',
		maxWidth : 220,
		name : 'deductionDate',
		value : new Date(),
		allowBlank : false,
		format : Helper.getDefaultDateFormat()
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Calculated By',
			forceSelection : true,
			allowBlank : false,
			width : '50%',
			maxWidth : 400,
			margin : '5 0 0 0',
			valueField : 'calcByValue',
			displayField : 'calcByDescription',
			queryMode : 'local',
			reference : 'calculateByField',
			bind : {
				store : '{calculatedByList}'
			},
			name : 'calculateBy'
		}, {
			xtype : 'customnumberfield',
			fieldLabel : 'Amount / Percentage',
			decimalPrecision : 2,
			width : '50%',
			labelWidth : 130,
			minValue : 1,
			maxWidth : 250,
			maxLength : 16,
			margin : '5 0 0 20',
			allowBlank : false,
			maxValue : 9999999,
			reference : 'calculateRateField',
			name : 'calculateRate'
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			pack : 'start',
			align : 'stretch'
		},
		anchor : '100%',
		items : [ {
			xtype : 'hiddenfield',
			name : 'vendorId',
			reference : 'txtVendorId',
			flex : 1
		}, {
			xtype : 'textfield',
			fieldLabel : 'Vendor Number',
			name : 'vendorNumber',
			margin : '5 0 0 0',
			maxWidth : 193,
			reference : 'txtVendorNumber',
			flex : 1,
			listeners : {
				change : 'onVendorNumberChange',
				specialkey : 'onVendorNumberEnterClick'
			}
		}, {
			xtype : 'button',
			width : 25,
			margin : '5 0 0 0',
			iconCls : 'magnifier-icon',
			listeners : {
				click : 'onFindVendorBtnClick'
			}
		}, {
			xtype : 'displayfield',
			margin : '5 0 0 203',
			labelWidth : 130,
			fieldLabel : 'Vendor Name',
			reference : 'txtVendorName',
			name : 'vendorName'
		} ]
	}, {
		xtype : 'fieldcontainer',
		reference : 'trackingKeysFieldSet',
		layout : {
			type : 'hbox',
			align : 'stretch',
			pack : 'start'
		},
		anchor : '100%',
		// padding : '5 5 0 0',
		defaults : {
			labelAlign : 'top',
			labelSeparator : '',
			width : '9%',
			hidden : false
		},

		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Tk1 Val',
			reference : 'tk1Name',
			maxWidth : 150,
			maxLength : 20,
			name : 'tk1Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk2 Val',
			reference : 'tk2Name',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'tk2Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk3 Val',
			reference : 'tk3Name',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'tk3Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk4 Val',
			reference : 'tk4Name',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'tk4Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk5 Val',
			reference : 'tk5Name',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'tk5Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk6 Val',
			reference : 'tk6Name',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'tk6Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk7 Val',
			reference : 'tk7Name',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'tk7Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk8 Val',
			reference : 'tk8Name',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'tk8Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk9 Val',
			reference : 'tk9Name',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'tk9Value'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Tk10 Val',
			reference : 'tk10Name',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : 'tk10Value'
		} ]
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Notes',
		anchor : '100%',
		maxWidth : 490,
		maxLength : 255,
		name : 'note'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			labelWidth : 100,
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
		} ]
	} ]
});