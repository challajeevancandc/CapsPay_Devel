/**
 * Admin's rules - Fringe Rule Lines form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-fringerulelinesform',
	bodyPadding : '5 0 5 10',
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
		anchor : '100%',
		labelAlign : 'top',
		labelSeparator : ''
	// labelStyle: 'font-weight:bold'
	},
	items : [
{
	xtype : 'form',
	reference : 'fringleLineEffectiveForm',
	border : false,
	autoHeight : true,
//	layout : 'column',
	items : [
	/*1st row*/
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [ {
			xtype : 'datefield',
			fieldLabel : 'Effective Date',
			width : '25%',
			maxWidth : 120,
			format : Helper.getDefaultDateFormat(),
			reference : 'effectiveDate',
			allowBlank : false,
			name : 'effectiveDate'
		}, {
			xtype : 'datefield',
			fieldLabel : 'Expiry Date',
			width : '25%',
			maxWidth : 120,
			format : Helper.getDefaultDateFormat(),
			margin : '0 0 0 10',
			reference : 'expiryDate',
			name : 'expiryDate'
		},
		{
			xtype : 'displayfield',
			fieldLabel : 'Blank',
			width : '25%',
			maxWidth : 260,
			labelStyle : 'visibility:hidden'
		},
		{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Effective-Dated rows',
			width : '25%',
			maxWidth : 130,
			margin : '0 0 0 10',
			valueField : 'effectiveDate',
			displayField : 'effectiveDate',
			reference : 'effectiveDateList',
			queryMode : 'local',
			bind : {
				store : '{fringeLineEfectiveDateComboList}'
			},
			submitValue : false,
			name : 'effectiveDate',
			listeners : {
				select : 'onEffectiveDateSelect'
			}
		}
		]
	}
	]},
	{
		xtype : 'form',
		reference : 'fringleRuleLineInfoForm',
		border : false,
		autoHeight : true,
//		layout : 'column',
		items : [
	/*2nd row*/
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [ /* hidden field is used to save the form */
		      	{
		    		xtype : 'customtextfield',
		    		fieldLabel : 'id FringeRuleLine',
		    		hidden : true,
		    		name : 'fringeLineId',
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
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Fringe Type & Sub-Type',
			width : '35%',
			maxWidth : 250,
			valueField : 'fringeTypeId',
			displayField : 'fringeTypes',
			queryMode : 'local',
			forceSelection : true,
			allowBlank : false,
			listConfig : {
				minWidth : 350
			},
			bind : {
				store : '{fringeTypeList}'
			},
			reference : 'fringeTypeCombo',
			name : 'fringeTypeId'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Pay To Employee',
			inputValue : 1,
			uncheckedValue : 0,
			width : '30%',
			maxWidth : 120,
			margin : '0 0 0 10',
			reference : 'payToEmployeeCheckBox',
			name : 'payToEmployee'
		},{
			xtype : 'checkbox',
			fieldLabel : 'Bill To Client',
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 10',
			width : '30%',
			maxWidth : 120,
			reference : 'billToClientCheckBox',
			name : 'billToClient'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'Pay Type Code',
			width : '25%',
			maxWidth : 130,
			margin : '0 0 0 10',
			reference : 'payTypeCodeField',
			name : 'payTypeCode'
		}
		]
	},
	/*3rd row*/
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [ {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			width : '35%',
			maxWidth : 250,
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Include Payments for:',
				width : '65%',
				maxWidth : 120
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Holiday Fringes',
				labelWidth : '120',
				inputValue : 1,
				uncheckedValue : 0,
				margin : '0 0 0 10',
				width : '40%',
				maxWidth : 130,
				reference : 'includeHolidayCheckBox',
				name : 'includeHoliday'
		}]},{
			xtype : 'checkbox',
			fieldLabel : 'Vacation Fringes',
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 10',
			width : '30%',
			maxWidth : 120,
			reference : 'includeVacationCheckBox',
			name : 'includeVacation'
		},{
			xtype : 'checkbox',
			fieldLabel : 'Gross',
			inputValue : 1,
			uncheckedValue : 0,
			width : '30%',
			maxWidth : 120,
			margin : '0 0 0 10',
			reference : 'includeGrossCheckBox',
			name : 'includeGross'
		},{
			xtype : 'checkbox',
			fieldLabel : 'Night Premium Gross',
			inputValue : 1,
			uncheckedValue : 0,
			margin : '0 0 0 10',
			reference : 'includeNpCheckBox',
			name : 'includeNp'
		}
		]
	}
	]},
	{
		xtype : 'form',
		reference : 'fringeLineRuleDetailForm',
		border : false,
		autoHeight : true,
//		layout : 'column',
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'fringeLineDetailId',
			hidden : true,
			name : 'fringeLineDetailId',
			anchor : '70%'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'vendorId',
			hidden : true,
			name : 'vendorId',
			reference : 'txtVendorId'
		},
	/*4th row*/
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'Amount(e.g. enter 3.719% as 0.03719)',
			width : '30%',
			labelWidth:250,
			maxWidth : 250,
			decimalPrecision : 6,
			cls:'fringeamount',
			reference : 'fringeAmountField',
			name : 'amount'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Multiplier Code',
			width : '35%',
			maxWidth : 250,
			margin : '0 0 0 10',
			valueField : 'multiplierCode',
			displayField : 'multiplierCodeDesc',
			queryMode : 'local',
			forceSelection : true,
			allowBlank : false,
			listConfig : {
				minWidth : 450
			},
			bind : {
				store : '{multiplierCodeList}'
			},
			reference : 'multiplierCodeCombo',
			name : 'multiplierCode'
		},{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Time Rounding Code',
			width : '25%',
			maxWidth : 130,
			margin : '0 0 0 10',
			valueField : 'roundingCode',
			displayField : 'roundingCodeDesc',
			queryMode : 'local',
			forceSelection : true,
			allowBlank : false,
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
		layout : 'hbox',
		defaults:{
			labelWidth : 120
		},
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'Min Units per TC',
			width : '30%',
			maxWidth : 120,
			decimalPrecision :4,
			name : 'minimumUnits'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Max Units per TC',
			width : '30%',
			maxWidth : 120,
			decimalPrecision : 4,
			margin : '0 0 0 10',
			name : 'maximumUnits'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Max Units per Day',
			width : '30%',
			maxWidth : 120,
			decimalPrecision : 4,
			margin : '0 0 0 10',
			name : 'maximumUnitsDaily'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Vendor Number',
			width : '30%',
			maxWidth : 120,
			margin : '0 0 0 10',
			reference : 'txtVendorNumber',
			name : 'vendorNumber',
			listeners : {
				change : 'onVendorNumberChange',
				specialkey : 'onVendorNumberEnterClick'
			}
		},
		{
			xtype : 'button',
			iconCls : 'magnifier-icon',
			cls : 'searchButton',
			tooltip : 'Find Vendor',
			margin : '23 10 0 10',
			listeners : {
				click : 'onFindVendorBtnClick'
			}
		},
		{
			xtype:'displayfield',
			fieldLabel : 'Vendor Name',
			margin : '0 0 0 10',
			reference : 'txtVendorName',
			name : 'vendorName'
		}
		
		]
	},
	/*6th row*/
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'Cap Daily',
			width : '20%',
			maxWidth : 120,
			name : 'capDaily'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Cap Episode',
			width : '20%',
			maxWidth : 120,
			margin : '0 0 0 10',
			name : 'capEpisode'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Cap Project',
			width : '20%',
			maxWidth : 120,
			margin : '0 0 0 10',
			name : 'capProject'
		},{
			xtype : 'customnumberfield',
			fieldLabel : 'Cap Annual',
			width : '20%',
			maxWidth : 120,
			margin : '0 0 0 10',
			name : 'capAnnual'
		},
		{
			xtype : 'customnumberfield',
			fieldLabel : 'Cap Annual per Client',
			width : '20%',
			maxWidth : 130,
			margin : '0 0 0 10',
			name : 'capAnnualPerClient'
		}		
		]
	},
	/*7th row*/
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Tk1 Val',
			width : '20%',
			maxWidth : 120,
			maxLength : 20,
			reference : 'tk1Name',
			name : 'tk1Value'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk2 Val',
			width : '20%',
			maxWidth : 120,
			maxLength : 20,
			margin : '0 0 0 10',
			reference : 'tk2Name',
			name : 'tk2Value'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk3 Val',
			maxLength : 20,
			width : '20%',
			maxWidth : 120,
			margin : '0 0 0 10',
			reference : 'tk3Name',
			name : 'tk3Value'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk4 Val',
			maxLength : 20,
			width : '20%',
			maxWidth : 120,
			margin : '0 0 0 10',
			reference : 'tk4Name',
			name : 'tk4Value'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk5 Val',
			maxLength : 20,
			width : '20%',
			maxWidth : 130,
			margin : '0 0 0 10',
			reference : 'tk5Name',
			name : 'tk5Value'
		}
		]
	},
	/*8th row*/
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		defaults:{
			labelSeparator:''
		},
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Tk6 Val',
			maxLength : 20,
			width : '20%',
			maxWidth : 120,
			reference : 'tk6Name',
			name : 'tk6Value'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk7 Val',
			maxLength : 20,
			width : '20%',
			maxWidth : 120,
			margin : '0 0 0 10',
			reference : 'tk7Name',
			name : 'tk7Value'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk8 Val',
			maxLength : 20,
			width : '20%',
			maxWidth : 120,
			margin : '0 0 0 10',
			reference : 'tk8Name',
			name : 'tk8Value'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk9 Val',
			maxLength : 20,
			width : '20%',
			maxWidth : 120,
			margin : '0 0 0 10',
			reference : 'tk9Name',
			name : 'tk9Value'
		},{
			xtype : 'customtextfield',
			fieldLabel : 'Tk10 Val',
			maxLength : 20,
			width : '20%',
			maxWidth : 130,
			margin : '0 0 0 10',
			reference : 'tk10Name',
			name : 'tk10Value'
		}
		]
	}
	]},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			width : '20%',
			maxWidth : 120,
			cls : 'fringelineruleCls',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'userId',
			cls : 'fringelineruleCls'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			cls : 'fringelineruleCls',
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			cls : 'fringelineruleCls',
			name : 'updateDatetime'
		} ]
	} ]
});