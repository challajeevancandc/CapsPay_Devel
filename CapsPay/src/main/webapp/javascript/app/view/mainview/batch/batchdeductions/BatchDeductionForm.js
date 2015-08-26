/**
 * Batch - Batch Deduction form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.batchdeductions.BatchDeductionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'batch-batchdeductionform',
	bodyPadding : '20 10 20 10',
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
		fieldLabel : 'IdBatchDeduction',
		hidden : true,
		name : 'id',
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
			forceSelection : true,
			allowBlank : false,
			width : '50%',
			maxWidth : 300,
			valueField : 'deductionType',
			displayField : 'description',
			queryMode : 'local',
			bind : {
				store : '{deductionTypeList}'
			},
			name : 'deductionType'
		}, {
			xtype : 'displayfield',
			fieldLabel : 'Description',
			name : 'description',
			margin : '0 0 0 20',
			width : '50%',
			maxWidth : 400
		} ]
	}, {
		xtype : 'datefield',
		fieldLabel : 'Deduction Date',
		anchor : '100%',
		maxWidth : 220,
		name : 'deductionDate',
		value : new Date(),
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
			maxWidth : 300,
			valueField : 'calcByValue',
			displayField : 'calcByDescription',
			queryMode : 'local',
			bind : {
				store : '{calculatedByList}'
			},
			name : 'calcByValue'
		}, {
			xtype : 'customnumberfield',
			fieldLabel : 'Amount / Percentage',
			decimalPrecision : 2,
			width : '50%',
			labelWidth : 140,
			maxWidth : 250,
			maxLength : 16,
			margin : '0 0 0 20',
			allowBlank : false,
			maxValue : 9999999,
			name : 'calculatedByAmtPercentage'
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '100%',
		items : [ {
			xtype : 'fieldcontainer',
			fieldLabel : 'Vendor Number',
			width : '50%',
			maxWidth : 300,
			layout : {
				type : 'hbox',
				pack : 'start',
				align : 'stretch'
			},
			items : [ {
				xtype : 'textfield',
				name : 'vendorNumber',
				flex : 1
			}, {
				xtype : 'button',
				width : 20,
				iconCls : 'magnifier-icon',
				listeners : {
					click : 'openVendorSearchWinFromBatchDeduction'
				}
			} ]

		}, {
			xtype : 'displayfield',
			fieldLabel : 'Vendor Name',
			width : '50%',
			maxWidth : 400,
			margin : '0 0 0 20',
			name : 'vendorName'
		} ]
	},
	{
		xtype : 'fieldcontainer',
		layout :{
			type:'hbox',
			align : 'stretch',
			pack:'start'
		},
		anchor : '100%',
//		padding : '5 5 0 0',
		defaults:{
			labelAlign:'top',
			labelSeparator:'',
			width:'9%',
			hidden : false
		},
		
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Tk1 Val',
			maxWidth : 150,
			maxLength : 20,
			name : ''
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk2 Val',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : ''
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk3 Val',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : ''
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk4 Val',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : ''
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk5 Val',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : ''
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk6 Val',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : ''
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk7 Val',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : ''
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk8 Val',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : ''
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk9 Val',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : ''
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk10 Val',
			maxWidth : 150,
			maxLength : 20,
			margin : '0 0 0 5',
			name : ''
		}  ]
	},
	{
		xtype : 'customtextarea',
		fieldLabel : 'Notes',
		anchor : '100%',
		maxWidth : 500,
		name : 'note'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		// anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'tbspacer',
			width : 50
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	} ]
});