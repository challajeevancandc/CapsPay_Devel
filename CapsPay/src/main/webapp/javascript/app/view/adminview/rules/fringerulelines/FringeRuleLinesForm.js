/**
 * Admin's rules - Fringe Rule Lines form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-fringerulelinesform',
	bodyPadding : '10 0 0 10',
	autoScroll : true,
	isDuplicateBtn:true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 100
	},
	fieldDefaults : {
		msgTarget : 'side',
		anchor : '100%',
		labelAlign : 'top'
	// labelStyle: 'font-weight:bold'
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'id FringeRuleLine',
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
	/*1st row*/
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [ {
			xtype : 'datefield',
			fieldLabel : 'Effective Date',
			width : '25%',
			maxWidth : 130,
			value : new Date(),
			format : Helper.getDefaultDateFormat(),
			name : 'effectiveDate'
		}, {
			xtype : 'datefield',
			fieldLabel : 'Expiry Date',
			width : '25%',
			maxWidth : 130,
			value : new Date(),
			format : Helper.getDefaultDateFormat(),
			margin : '0 0 0 25px',
			name : 'expiryDate'
		},{
			xtype : 'tbspacer',
			width : 170
		}, {
			xtype : 'combo',
			fieldLabel : 'Effective-Dated rows',
			width : '25%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			name : 'effectiveDateRows'
		}
		]
	},
	/*2nd row*/
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [ {
			xtype : 'combo',
			fieldLabel : 'Fringe Type & Sub-Type',
			width : '35%',
			maxWidth : 250,
			valueField : 'id',
			displayField : 'fringeTypes',
			queryMode : 'local',
			forceSelection : true,
			listConfig : {
				minWidth : 350
			},
			bind : {
				store : '{fringeTypeList}'
			},
			name : 'idfrFringeType'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Pay To Employee',
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 10px',
			name : 'payToEmployee'
		},{
			xtype : 'checkbox',
			fieldLabel : 'Bill To Client',
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 10px',
			name : 'billToClient'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Pay Type Code',
			width : '25%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			name : 'payTypeCode'
		}
		]
	},
	/*3rd row*/
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Include Payments for',
//			width : '15%',
//			maxWidth : 250
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Holiday Fringes',
			inputValue : 1,
			uncheckedValue : 0,
			labelSeparator:'',
			margin : '0 0 0 10px',
			name : 'includeHoliday'
		},{
			xtype : 'checkbox',
			fieldLabel : 'Vacation Fringes',
			inputValue : 1,
			uncheckedValue : 0,
			labelSeparator:'',
			margin : '0 0 0 30px',
			name : 'includeVacation'
		},{
			xtype : 'checkbox',
			fieldLabel : 'Gross',
			inputValue : 1,
			uncheckedValue : 0,
			labelSeparator:'',
			margin : '0 0 0 30px',
			name : 'includeGross'
		},{
			xtype : 'checkbox',
			fieldLabel : 'Night Premium Gross',
			inputValue : 1,
			uncheckedValue : 0,
			labelSeparator:'',
			margin : '0 0 0 30px',
			name : 'includeNP'
		}
		]
	},
	/*4th row*/
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'Amount(e.g. enter 3.719% as 0.03719)',
			width : '35%',
			labelWidth:240,
			maxWidth : 240,
			cls:'fringeamount',
			name : 'amount'
		}, {
			xtype : 'combo',
			fieldLabel : 'Multiplier Code',
			width : '25%',
			maxWidth : 120,
			margin : '0 0 0 10px',
			valueField : 'multiplierCode',
			displayField : 'multiplierCodeDesc',
			queryMode : 'local',
			forceSelection : true,
			listConfig : {
				minWidth : 500
			},
			bind : {
				store : '{multiplierCodeList}'
			},
			name : 'multiplierCode'
		},{
			xtype : 'combo',
			fieldLabel : 'Time Rounding Code',
			width : '25%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			valueField : 'roundingCode',
			displayField : 'roundingCodeDesc',
			queryMode : 'local',
			forceSelection : true,
//			listConfig : {
//				minWidth : 500
//			},
			bind : {
				store : '{roundingCodeList}'
			},
			name : 'roundingCode'
		}
		]
	},
	/*5th row*/
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'Min Units per TC',
			width : '35%',
			maxWidth : 120,
			name : 'minUnits'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Max Units per TC',
			width : '35%',
			maxWidth : 120,
			margin : '0 0 0 10px',
			name : 'maxUnits'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Max Units per Day',
			width : '35%',
			maxWidth : 120,
			margin : '0 0 0 10px',
			name : 'maxUnitsDaily'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Vendor Number',
			width : '35%',
			maxWidth : 120,
			margin : '0 0 0 10px',
			name : ''
		},
		{
			xtype : 'button',
			iconCls : 'magnifier-icon',
			tooltip : 'Find Vendor',
			margin : '25 10 0 10',
			listeners : {
				click : 'onFindVendorBtnClick'
			}
		},
		{
			xtype:'displayfield',
			fieldLabel : 'Vendor Name',
			margin : '0 0 0 10px',
			name : ''
		}
		
		]
	},
	/*6th row*/
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'Cap Daily',
			width : '35%',
			maxWidth : 120,
			name : 'capDaily'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Cap Episode',
			width : '35%',
			maxWidth : 120,
			margin : '0 0 0 10px',
			name : 'capEpisode'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Cap Project',
			width : '35%',
			maxWidth : 120,
			margin : '0 0 0 10px',
			name : 'capProject'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Cap Annual',
			width : '35%',
			maxWidth : 120,
			margin : '0 0 0 10px',
			name : 'capAnnual'
		},
		{
			xtype : 'customnumberfield',
			fieldLabel : 'Cap Annual per Client',
			width : '35%',
			maxWidth : 130,
			margin : '0 0 0 10px',
			name : 'capAnnualPerClient'
		}		
		]
	},
	/*7th row*/
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Tk1 Val',
			width : '25%',
			maxWidth : 100,
			name : 'tk1Val'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk2 Val',
			width : '25%',
			maxWidth : 100,
			margin : '0 0 0 5px',
			name : 'tk2Val'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk3 Val',
			width : '25%',
			maxWidth : 100,
			margin : '0 0 0 5px',
			name : 'tk3Val'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk4 Val',
			width : '25%',
			maxWidth : 100,
			margin : '0 0 0 5px',
			name : 'tk4Val'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk5 Val',
			width : '25%',
			maxWidth : 100,
			margin : '0 0 0 5px',
			name : 'tk5Val'
		}
		]
	},
	/*8th row*/
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Tk6 Val',
			width : '25%',
			maxWidth : 100,
//			margin : '0 0 0 5px',
			name : 'tk6Val'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk7 Val',
			width : '25%',
			maxWidth : 100,
			margin : '0 0 0 5px',
			name : 'tk7Val'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk8 Val',
			width : '25%',
			maxWidth : 100,
			margin : '0 0 0 5px',
			name : 'tk8Val'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk9 Val',
			width : '25%',
			maxWidth : 100,
			margin : '0 0 0 5px',
			name : 'tk9Val'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk10 Val',
			width : '25%',
			maxWidth : 100,
			margin : '0 0 0 5px',
			name : 'tk10Val'
		}
		]
	},
	{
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