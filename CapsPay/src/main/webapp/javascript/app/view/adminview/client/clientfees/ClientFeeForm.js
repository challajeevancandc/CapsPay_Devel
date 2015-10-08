/**
 * Client - Client Fee form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfees.ClientFeeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'client-clientfeeform',
	bodyPadding : '5 10 10 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelWidth : 100,
		labelSeparator : ''
	},
	defaults : {
		anchor : '100%'
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Client Fee Id',
		hidden : true,
		name : 'clientFeeId'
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
		items : [ {
			columnWidth : 0.5,
			maxWidth:600,
			xtype : 'container',
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Fee Type',
				reference : 'feeTypeCombo',
				bind : {
					store : '{feeTypeComboList}'
				},
				maxWidth : 600,
				width:'90%',
				allowBlank : false,
				forceSelection : true,
				valueField : 'feeTypeId',
				displayField : 'feeType',
				queryMode : 'local',
				name : 'feeTypeId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Cost Code',
				maxWidth : 250,
				width:'90%',
				name : 'costCode',
				maxLength : 50
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Default',
				width:'90%',
				checked:true,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isDefault',
				reference : 'defaultCheckBoxField'
				/*	,
				listeners : {
					change : 'onDefaultValueChange'
				}*/
			}, {
				xtype : 'customnumberfield',
				fieldLabel : 'Rate',
				width:'90%',
				maxWidth : 250,
				decimalPrecision : 4,
				name : 'rate',
				maxValue : 9999999,
				maxLength : 16
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Default Rate',
				maxWidth : 250,
				name : 'defaultRate'
			} ]

		}, 
		{
			columnWidth : 0.5,
			maxWidth:550,
			xtype : 'container',
			layout : 'column',
			items : [
			         
			         
			    {
				xtype : 'fieldcontainer',
				layout : {
					type  : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin :'0 20 0 0'
				},
				items : [
				  {
					  xtype : 'displayfield',
					  labelWidth:150,
					  fieldLabel : 'blank',
					  labelStyle : 'visibility:hidden;'
				  },       
				{
					xtype : 'displayfield',
					width : 100,
					fieldLabel : 'Payroll Weeks'
				},
				{
					xtype : 'displayfield',
					labelWidth : 150,
					fieldLabel : 'Total Payroll Gross'
				}
				]
			},
			 {
				xtype : 'fieldcontainer',
				layout : {
					type  : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin :'0 20 0 0'
				},
				items : [
				  {
					  xtype : 'displayfield',
					  labelWidth:150,
					  fieldLabel : 'Not Before Client Payroll'
				  }, 
				  {
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						reference : 'notBeforeClientPayrollWeeksDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'notBeforeClientPayrollWeeks'
					},
					{
						xtype : 'numberfield',
						width : 100,
						name : 'notBeforeClientPayrollWeeks',
						reference : 'notBeforeClientPayrollWeeksNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals: false,
						value : 0,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxLength : 4
					},
					 {
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						reference : 'notBeforeClientTotalGrossDisplayField',
						name : 'notBeforeClientTotalGross'
					}, 
					{
						xtype : 'customnumberfield',
						width : 100,
						name : 'notBeforeClientTotalGross',
						reference : 'notBeforeClientTotalGrossNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals: false,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxValue : 9999999
					}
				]
			},
			 {
				xtype : 'fieldcontainer',
				layout : {
					type  : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin :'0 20 0 0'
				},
				items : [
				  {
					  xtype : 'displayfield',
					  labelWidth:150,
					  fieldLabel : 'blank',
					  labelStyle : 'visibility:hidden;'
				  },       
				{
					xtype : 'displayfield',
					width : 100,
					fieldLabel : 'Min'
				},
				{
					xtype : 'displayfield',
					fieldLabel : 'Cap'
				}
				]
			},
			 {
				xtype : 'fieldcontainer',
				layout : {
					type  : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin :'0 20 0 0'
				},
				items : [
				  {
					  xtype : 'displayfield',
					  labelWidth:150,
					  fieldLabel : 'Person Invoice Amt'
				  }, 
				  {
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						reference : 'minPersonInvoiceAmtDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'minimumPersonInvoiceAmount'
					},
					{
						xtype : 'customnumberfield',
						width : 100,
						name : 'minimumPersonInvoiceAmount',
						reference : 'minPersonInvoiceAmtNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals : false,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxValue : 9999999
					},
					{
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						reference : 'capPersonInvoiceAmtDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'capPersonInvoiceAmount'
					}, 
					{
						xtype : 'customnumberfield',
						width : 100,
						name : 'capPersonInvoiceAmount',
						reference : 'capPersonInvoiceAmtNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals: false,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxValue : 9999999
					}
				]
			},
			 {
				xtype : 'fieldcontainer',
				layout : {
					type  : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin :'0 20 0 0'
				},
				items : [
				  {
					  xtype : 'displayfield',
					  labelWidth:150,
					  fieldLabel : 'Person Day Invoice Amt'
				  }, 
				  {
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						reference : 'minPersonDayInvoiceAmtDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'minimumPersonDayInvoiceAmount'
					},
					{
						xtype : 'customnumberfield',
						width : 100,
						name : 'minimumPersonDayInvoiceAmount',
						reference : 'minPersonDayInvoiceAmtNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals: false,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxValue : 9999999
					},
					{
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						reference : 'capPersonDayInvoiceAmtDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'capPersonDayInvoiceAmount'
					},
					{
						xtype : 'customnumberfield',
						width : 100,
						name : 'capPersonDayInvoiceAmount',
						reference : 'capPersonDayInvoiceAmtNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals: false,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxValue : 9999999
					}
				]
			},
			 {
				xtype : 'fieldcontainer',
				layout : {
					type  : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin :'0 20 0 0'
				},
				items : [
				  {
					  xtype : 'displayfield',
					  labelWidth:150,
					  fieldLabel : 'Person Period Invoice Amt'
				  }, 
				  {
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						reference : 'minPersonPeriodInvoiceAmtDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'minimumPersonPeriodInvoiceAmount'
					},
					{
						xtype : 'customnumberfield',
						width : 100,
						name : 'minimumPersonPeriodInvoiceAmount',
						reference : 'minPersonPeriodInvoiceAmtNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals: false,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxValue : 9999999
					},
					{
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						reference : 'capPersonPeriodInvoiceAmtDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'capPersonPeriodInvoiceAmount'
					},
					{
						xtype : 'customnumberfield',
						width : 100,
						name : 'capPersonPeriodInvoiceAmount',
						reference : 'capPersonPeriodInvoiceAmtNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals: false,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxValue : 9999999
					}
				]
			},
			 {
				xtype : 'fieldcontainer',
				layout : {
					type  : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin :'0 20 0 0'
				},
				items : [
				  {
					  xtype : 'displayfield',
					  labelWidth:150,
					  fieldLabel : 'Total Person YTD Amt'
				  }, 
				  /*{
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						style : 'visibility : hidden;',
						reference : 'minTotalPersonYtdAmtDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'minTotalPersonYtdAmt'
					},
					{
						xtype : 'customnumberfield',
						width : 100,
						style : 'visibility : hidden;',
						submitValue : false,
						name : 'minTotalPersonYtdAmt',
						reference : 'minTotalPersonYtdAmtNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals: false,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxValue : 9999999
					},*/
					{
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						reference : 'capTotalPersonYtdAmtDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'capPersonYTDAmount'
					},
					{
						xtype : 'customnumberfield',
						width : 100,
						name : 'capPersonYTDAmount',
						reference : 'capTotalPersonYtdAmtNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals: false,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxValue : 9999999
					}
				]
			},
			 {
				xtype : 'fieldcontainer',
				layout : {
					type  : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin :'0 20 0 0'
				},
				items : [
				  {
					  xtype : 'displayfield',
					  labelWidth:150,
					  fieldLabel : 'Total Invoice Amt'
				  }, 
				  {
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						reference : 'minTotalInvoiceAmtDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'minimumInvoiceAmount'
					},
					{
						xtype : 'customnumberfield',
						width : 100,
						name : 'minimumInvoiceAmount',
						reference : 'minTotalInvoiceAmtNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals: false,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxValue : 9999999
					},
					{
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						reference : 'capTotalInvoiceAmtDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'capTotalInvoiceAmount'
					},
					{
						xtype : 'customnumberfield',
						width : 100,
						name : 'capTotalInvoiceAmount',
						reference : 'capTotalInvoiceAmtNumberField',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						allowDecimals: false,
						minValue : 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger : true,
					    keyNavEnabled : false,
					    maxValue : 9999999
					}
				]
			},
			 {
				xtype : 'fieldcontainer',
				layout : {
					type  : 'hbox'
				},
				defaults : {
					labelSeparator : '',
					margin :'0 20 0 0'
				},
				items : [
				  {
					  xtype : 'displayfield',
					  labelWidth:150,
					  fieldLabel : 'Not Before Pay Date'
				  }, 
				  {
						xtype : 'displayfield',
						width : 100,
						submitValue : false,
						reference : 'notBeforePayDateDisplayField',
						bind:{
							hidden : '{!defaultCheckBoxField.checked}'
						},
						name : 'notBeforePayDate'
					},{
						xtype : 'datefield',
						width : 100,
						format : Helper.getDefaultDateFormat(),
						name : 'notBeforePayDate',
						bind:{
							hidden : '{defaultCheckBoxField.checked}'
						},
						reference : 'notBeforePayDateField'
					}
				]
			}
			]
		}
		
		
		
		
		
		
		
		//default value when 
		/*{
			columnWidth : 0.5,
			maxWidth:600,
			xtype : 'container',
			layout : 'column',
			items : [ {
				columnWidth : 0.4,
				xtype : 'container',
				defaults : {
					labelSeparator : '',
					labelWidth:220
				},
				layout : {
					type : 'vbox',
					align : 'stretch',
					pack : 'start'
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Not Before Client Payroll'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Blank',
					labelStyle : 'visibility:hidden;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Person Invoice Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Person Day Invoice Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Person Period Invoice Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Total Person YTD Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Total Invoice Amt'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Not Before Pay Date'
				}, ]
			}, {
				columnWidth : 0.3,
				xtype : 'container',
				defaults : {
					labelSeparator : ''
				},
				layout : {
					type : 'vbox',
					align : 'stretch',
					pack : 'start'
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Payroll Weeks',
				},
				{
					xtype : 'displayfield',
					submitValue : false,
					reference : 'notBeforeClientPayrollWeeksDisplayField',
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					name : 'notBeforeClientPayrollWeeks'
				},
				{
					xtype : 'numberfield',
					name : 'notBeforeClientPayrollWeeks',
					reference : 'notBeforeClientPayrollWeeksNumberField',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					allowDecimals: false,
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    maxLength : 4
				},
				
				{
					xtype : 'displayfield',
					fieldLabel : 'Min',
				}, {
					xtype : 'displayfield',
					submitValue : false,
					reference : 'minPersonInvoiceAmtDisplayField',
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					name : 'minPersonInvoiceAmt'
				},
				{
					xtype : 'customnumberfield',
					name : 'minPersonInvoiceAmt',
					reference : 'minPersonInvoiceAmtNumberField',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					allowDecimals : false,
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    maxValue : 9999999
				},
				{
					xtype : 'displayfield',
					submitValue : false,
					reference : 'minPersonDayInvoiceAmtDisplayField',
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					name : 'minPersonDayInvoiceAmt'
				},
				{
					xtype : 'customnumberfield',
					name : 'minPersonDayInvoiceAmt',
					reference : 'minPersonDayInvoiceAmtNumberField',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					allowDecimals: false,
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    maxValue : 9999999
				},
				
				{
					xtype : 'displayfield',
					submitValue : false,
					reference : 'minPersonPeriodInvoiceAmtDisplayField',
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					name : 'minPersonPeriodInvoiceAmt'
				},
				{
					xtype : 'customnumberfield',
					name : 'minPersonPeriodInvoiceAmt',
					reference : 'minPersonPeriodInvoiceAmtNumberField',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					allowDecimals: false,
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    maxValue : 9999999
				},
				
				{
					xtype : 'displayfield'
				}, {
					xtype : 'displayfield',
					submitValue : false,
					reference : 'minTotalInvoiceAmtDisplayField',
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					name : 'minTotalInvoiceAmt'
				},
				{
					xtype : 'customnumberfield',
					name : 'minTotalInvoiceAmt',
					reference : 'minTotalInvoiceAmtNumberField',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					allowDecimals: false,
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    maxValue : 9999999
				},
				{
					xtype : 'displayfield',
					submitValue : false,
					reference : 'notBeforePayDateDisplayField',
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					name : 'notBeforePayDate'
				},{
					xtype : 'datefield',
					format : Helper.getDefaultDateFormat(),
					name : 'notBeforePayDate',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					reference : 'notBeforePayDateField'
				} ]
			}, {
				columnWidth : 0.3,
				xtype : 'container',
				defaults : {
					labelSeparator : '',
					labelWidth:130
				},
				layout : {
					type : 'vbox',
					align : 'stretch',
					pack : 'start'
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Total Payroll Gross',
				}, {
					xtype : 'displayfield',
					submitValue : false,
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					reference : 'notBeforeClientTotalGrossDisplayField',
					name : 'notBeforeClientTotalGross'
				}, 
				{
					xtype : 'customnumberfield',
					name : 'notBeforeClientTotalGross',
					reference : 'notBeforeClientTotalGrossNumberField',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					allowDecimals: false,
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    maxValue : 9999999
				},
				{
					xtype : 'displayfield',
					fieldLabel : 'Cap',
				},
				{
					xtype : 'displayfield',
					submitValue : false,
					reference : 'capPersonInvoiceAmtDisplayField',
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					name : 'capPersonInvoiceAmt'
				}, 
				{
					xtype : 'customnumberfield',
					name : 'capPersonInvoiceAmt',
					reference : 'capPersonInvoiceAmtNumberField',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					allowDecimals: false,
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    maxValue : 9999999
				},
				{
					xtype : 'displayfield',
					submitValue : false,
					reference : 'capPersonDayInvoiceAmtDisplayField',
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					name : 'capPersonDayInvoiceAmt'
				},
				{
					xtype : 'customnumberfield',
					name : 'capPersonDayInvoiceAmt',
					reference : 'capPersonDayInvoiceAmtNumberField',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					allowDecimals: false,
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    maxValue : 9999999
				},
				{
					xtype : 'displayfield',
					submitValue : false,
					reference : 'capPersonPeriodInvoiceAmtDisplayField',
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					name : 'capPersonPeriodInvoiceAmt'
				},
				{
					xtype : 'customnumberfield',
					name : 'capPersonPeriodInvoiceAmt',
					reference : 'capPersonPeriodInvoiceAmtNumberField',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					allowDecimals: false,
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    maxValue : 9999999
				},
				{
					xtype : 'displayfield',
					submitValue : false,
					reference : 'capTotalPersonYtdAmtDisplayField',
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					name : 'capTotalPersonYtdAmt'
				},
				{
					xtype : 'customnumberfield',
					name : 'capTotalPersonYtdAmt',
					reference : 'capTotalPersonYtdAmtNumberField',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					allowDecimals: false,
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    maxValue : 9999999
				},
				{
					xtype : 'displayfield',
					submitValue : false,
					reference : 'capTotalInvoiceAmtDisplayField',
					bind:{
						hidden : '{!defaultCheckBoxField.checked}'
					},
					name : 'capTotalInvoiceAmt'
				},
				{
					xtype : 'customnumberfield',
					name : 'capTotalInvoiceAmt',
					reference : 'capTotalInvoiceAmtNumberField',
					bind:{
						hidden : '{defaultCheckBoxField.checked}'
					},
					allowDecimals: false,
					minValue : 0, //prevents negative numbers
				    // Remove spinner buttons, and arrow key and mouse wheel listeners
				    hideTrigger : true,
				    keyNavEnabled : false,
				    maxValue : 9999999
				}
				]
			} ]
		}*/
		
		
		
		
		
		
		
		
		]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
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