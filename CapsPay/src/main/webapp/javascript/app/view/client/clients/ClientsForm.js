Ext.define('CapsPay.view.client.clients.ClientsForm', {
	extend : 'CapsPay.view.common.CustomForm',
	//extend:'Ext.form.Panel',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'clientsform',
	bodyPadding : '20 0 20 0',
	autoScroll : true,
//	layout: 'fit',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},

	items : [ 
	   	  
	     	/*1st row*/  
	     	{
	     		xtype : 'container',
	     		layout : 'hbox',
	     		margin : '0 5 5 0',
	     		items : [ {
//	     			columnWidth : .30,
	     			xtype : 'textfield',
	     			fieldLabel : 'Client Name',
	     			name : 'clientName',
	     			labelWidth : 130,
	     			width : '38%',
	     		}, {
//	     			columnWidth : .30,
	     			xtype : 'textfield',
	     			fieldLabel : 'Client Email',
	     			labelWidth : 180,
	     			padding : '0 0 0 30',
	     			name : 'ClientCoordinatorEmail',
	     			width : '38%',

	     		} ]
	     	},
	     	/*1st row end*/
	     	/*2nd row*/
	     	{
	     		xtype : 'container',
	     		//               fieldLabel: 'Time worked',
	     		//               combineErrors: false,
	     		layout : {
	     			type : 'hbox',
	     		},

	     		items : [ {
//	     			columnWidth : .15,
	     			name : 'Idclient',
	     			xtype : 'numberfield',
	     			width : '20%',
	     			labelWidth : 130,
	     			hideTrigger:true,
	     			fieldLabel : 'Client Number',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : .15,
	     			name : 'feinNumber',
	     			xtype : 'numberfield',
	     			width : '17%',
	     			hideTrigger:true,
	     			padding : '0 0 0 27px',
	     			fieldLabel : 'FEIN Number',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : 25,
	     			xtype : 'combobox',
	     			fieldLabel : 'CAPS Coordinator',
	     			labelWidth : 180,
	     			name:'CapsCoordinatorEmail',
	     			width:'38%',
	     			padding : '0 0 0 30px',
	     		},
	     		{
//	     			columnWidth : .5,
	     			xtype : 'combobox',
//	     			fieldLabel : 'CAPS Coordinator',
//	     			labelWidth : 130,
	     			name:'CapsCoordinatorEmail2',
	     			width:'17%',
	     			padding : '0 0 0 15px',
	     		},
	     		]

	     	},
	     	/*2nd row end*/
	     	
	     	/*3rd row*/
	     	{
	     		xtype : 'container',
	     		layout : 'column',
	     		padding : '5 0 0 0',
	     		items : [ {
//	     			columnWidth : .30,
	     			xtype : 'combobox',
	     			fieldLabel : 'Client Type',
	     			name : 'ClientType',
	     			labelWidth : 130,
	     			width:'25%',
	     			
	     		},
	     		{
//	      		   columnWidth:.10,
	      		   xtype:'checkbox',
	      		   labelWidth:180,
	      		   fieldLabel:'Allow External Use',
	      		   name:'allowExternalUse',
	      		   padding : '0 0 0 165px',
	      	   	},
	      	   	{
//	      		   columnWidth:.10,
	      		   xtype:'checkbox',
	      		   labelWidth:200,
	      		   fieldLabel:'Hide Gross From Project User',
	      		   name:'hideGrossFromProjectUser'
	      	   	},
	     		]
	     	},
	     	
	     	/*3rd row end*/
	     	
	     	/*4th row */
	     	{
	     		xtype : 'container',
	     		layout : 'column',
	     		padding : '5 0 0 0',
	     		items : [ {
//	     			columnWidth : .30,
	     			xtype : 'combobox',
	     			fieldLabel : 'Tracking Key Set',
	     			name : 'IdTrackingKeySet',
	     			labelWidth : 130,
	     			width:'25%',
	     			flex:1
	     			
	     		},
	     		{
//	      		   columnWidth:.10,
	      		   xtype:'combobox',
	      		   labelWidth:180,
	      		   fieldLabel:'Default Project Special Rule',
	      		   name:'defaultProjectSpecialRule',
	      		   padding : '0 0 0 165px',
	      		   width : '25%',
	      	   	}
	      	   	
	     		]
	     	},
	     	/*4th row end*/
	     	/*5th row*/
	     	{
	     		xtype : 'container',
	     		padding : '5 0 0 0',
	     		layout : {
	     			type : 'hbox',
	     		},

	     		items : [ {
//	     			columnWidth : .15,
	     			name : 'AmDept',
	     			xtype : 'combobox',
	     			width : '20%',
	     			labelWidth : 130,
//	     			hideTrigger:true,
	     			fieldLabel : 'Default Department',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : .15,
	     			name : 'UserIdPrefix',
	     			xtype : 'textfield',
	     			width : '17%',
//	     			hideTrigger:true,
	     			padding : '0 0 0 27px',
	     			fieldLabel : 'User Id Prefix',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : 25,
	     			xtype : 'combobox',
	     			fieldLabel : 'Time Card SOW',
	     			labelWidth : 180,
	     			name:'TimeCardSOW',
	     			width:'38%',
	     			padding : '0 0 0 30px',
	     		}
	     		]

	     	},
	     	/*5th row end*/
	     	
	     	/*6th row*/
	     	{
	     		xtype : 'container',
	     		padding : '5 0 0 0',
	     		layout : {
	     			type : 'hbox',
	     		},

	     		items : [ {
//	     			columnWidth : .15,
	     			name : 'waiveMp',
	     			xtype : 'checkbox',
//	     			width : '20%',
	     			labelWidth : 130,
//	     			hideTrigger:true,
	     			fieldLabel : 'Waive Mp',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : .15,
	     			name : 'useCostcodeMapping',
	     			xtype : 'checkbox',
//	     			width : '17%',
//	     			hideTrigger:true,
	     			labelWidth : 160,
	     			padding : '0 0 0 180px',
	     			fieldLabel : 'Use Costcode Mapping',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : 25,
	     			xtype : 'combobox',
	     			fieldLabel : 'Producers Week SOW',
	     			labelWidth : 180,
	     			name:'ProducersWeekSow',
	     			width:'38%',
	     			padding : '0 0 0 30px',
	     		}
	     		]

	     	},
	     	/*6th row end*/
	     	/*7th row*/
	     	{
	     		xtype : 'container',
	     		padding : '5 0 0 0',
	     		layout : {
	     			type : 'hbox',
	     		},

	     		items : [ {
//	     			columnWidth : .15,
	     			name : 'homeVenue',
	     			xtype : 'textfield',
	     			width : '20%',
	     			labelWidth : 130,
//	     			hideTrigger:true,
	     			fieldLabel : 'Home Venue',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : .15,
	     			name : 'inclGoldHrsinWeekGty',
	     			xtype : 'checkbox',
//	     			width : '17%',
//	     			hideTrigger:true,
	     			labelWidth : 160,
	     			padding : '0 0 0 30px',
	     			fieldLabel : 'Incl Gold Hrs in Week Gty',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : 25,
	     			xtype : 'datefield',
	     			fieldLabel : 'Default Producers Wk',
	     			labelWidth : 180,
	     			name:'defaultProducersWk',
	     			width:'25%',
	     			padding : '0 0 0 30px',
	     		},
	     		{
//	     			columnWidth : 25,
	     			xtype : 'combo',
	     			fieldLabel : 'Premium OT',
	     			labelWidth : 90,
	     			name:'premiumOT',
	     			width:'20%',
	     			padding : '0 0 0 10px',
	     		}
	     		]

	     	},
	     	/*7th row end*/
	     	
	     	/*8th row*/
	     	{
	     		xtype : 'container',
	     		padding : '5 0 0 0',
	     		layout : {
	     			type : 'hbox',
	     		},

	     		items : [ {
//	     			columnWidth : .15,
	     			name : 'IsActive',
	     			xtype : 'checkbox',
//	     			width : '20%',
	     			labelWidth : 130,
//	     			hideTrigger:true,
	     			fieldLabel : 'Active',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : .15,
	     			name : 'UnlockCommOccPayRates',
	     			xtype : 'checkbox',
//	     			width : '17%',
//	     			hideTrigger:true,
	     			labelWidth : 250,
	     			padding : '0 0 0 90px',
	     			fieldLabel : 'Unlock Commercial Job-title Pay-Rates',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : 25,
	     			xtype : 'combobox',
	     			fieldLabel : 'Billing Pool',
	     			labelWidth : 180,
	     			name:'billingPool',
	     			width:'25%',
	     			padding : '0 0 0 30px',
	     		}
	     		]

	     	},
	     	/*8th row end*/
	     	
	     	/*9th row*/
	     	{
	     		xtype : 'container',
	     		layout : 'column',
	     		padding : '5 0 0 0',
	     		items : [ {
//	     			columnWidth : .30,
	     			xtype : 'combobox',
	     			fieldLabel : 'Report Group',
	     			name : 'IdreportGroup',
	     			labelWidth : 130,
	     			width:'25%',
	     			
	     		},
	     		{
//	      		   columnWidth:.10,
	      		   xtype:'combobox',
	      		   labelWidth:180,
	      		   fieldLabel:'Product Line',
	      		   name:'IdproductLine',
	      		   padding : '0 0 0 165px',
	      	   	}
	     		]
	     	},
	     	
	     	/*9th row end*/
	     	
	     	/*10th row*/
	     	{
	     		xtype : 'container',
	     		layout : 'column',
	     		padding : '5 0 0 0',
	     		items : [ {
//	     			columnWidth : .30,
	     			xtype : 'combobox',
	     			fieldLabel : 'Disk Format',
	     			name : 'IddiskFormat',
	     			labelWidth : 130,
	     			width:'25%',
	     			
	     		},
	     		{
//	      		   columnWidth:.10,
	      		   xtype:'combobox',
	      		   labelWidth:180,
	      		   fieldLabel:'WC Group',
	      		   name:'IdwcGroup',
//	      		   width:'35%',
	      		   padding : '0 0 0 165px',
	      	   	}
	     		]
	     	},
	     	
	     	/*10th row end*/
	     	
	     	/*11th row*/
	     	{
	     		xtype : 'container',
	     		layout : 'column',
	     		padding : '5 0 0 0',
	     		items : [ {
//	     			columnWidth : .30,
	     			xtype : 'combobox',
	     			fieldLabel : 'Cost Group',
	     			name : 'IdcostGroup',
	     			labelWidth : 130,
	     			width:'25%',
	     			
	     		},
	     		{
//	      		   columnWidth:.10,
	      		   xtype:'combobox',
	      		   labelWidth:180,
	      		   fieldLabel:'Check Stub Detail',
	      		   name:'CheckStubDetail',
	      		   padding : '0 0 0 165px',
	      	   	}
	     		]
	     	},
	     	
	     	/*11th row end*/
	     	
	     	/*12th row*/
	     	{
	     		xtype : 'container',
	     		layout : 'column',
	     		padding : '5 0 0 0',
	     		items : [ {
//	     			columnWidth : .30,
	     			xtype : 'datefield',
	     			fieldLabel : 'Start Of 1st WorkPeriod (blank or start of 2013)',
	     			name : 'startofworkperiod',
	     			labelWidth : 130,
	     			width:'20%',
	     			
	     		},
	     		
	     		]
	     	},
	     	
	     	/*12th row end*/
	     	
	     	/*13th row*/  
	     	{
	     		xtype : 'container',
	     		layout : 'hbox',
	     		margin : '0 0 5 0',
	     		items : [ {
//	     			columnWidth : .30,
	     			xtype : 'combobox',
	     			fieldLabel : 'Client Parent',
	     			name : 'clientParent',
	     			labelWidth : 130,
	     			width : '25%',
	     		}, {
//	     			columnWidth : .30,
	     			xtype : 'checkbox',
	     			fieldLabel : 'Force SUI on Res',
	     			labelWidth : 120,
	     			padding : '0 0 0 40',
	     			name : 'forceSUIonRes',
//	     			width : '38%',

	     		},{
//	     			columnWidth : .30,
	     			xtype : 'checkbox',
	     			fieldLabel : 'Force WC on Res',
	     			labelWidth : 120,
	     			padding : '0 0 0 10',
	     			name : 'forceSUIonRes',
//	     			width : '38%',

	     		},{
//	     			columnWidth : .30,
	     			xtype : 'combobox',
	     			fieldLabel : 'Credit Term',
	     			labelWidth : 100,
	     			padding : '0 0 0 10',
	     			name : 'CreditTerms',
	     			width : '18%',

	     		},
	     		]
	     	},
	     	/*13th row end*/
	     	
	     	/*14th row*/
	     	{
	     		xtype : 'container',
	     		padding : '5 0 0 0',
	     		layout : {
	     			type : 'hbox',
	     		},

	     		items : [ {
//	     			columnWidth : .15,
	     			name : 'autoTimecardRefresh',
	     			xtype : 'checkbox',
//	     			width : '20%',
	     			labelWidth : 130,
//	     			hideTrigger:true,
	     			fieldLabel : 'Auto Timecard Refresh',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : .15,
	     			name : 'useShow',
	     			xtype : 'checkbox',
//	     			width : '17%',
//	     			hideTrigger:true,
	     			labelWidth : 110,
	     			padding : '0 0 0 20px',
	     			fieldLabel : 'Use Show/Maint',
	     		//                      allowBlank: false
	     		}, {
//	     			columnWidth : 25,
	     			xtype : 'checkbox',
	     			fieldLabel : 'No Billing Cutoffs',
	     			labelWidth : 120,
	     			name:'nobillingcutoffs',
//	     			width:'38%',
	     			padding : '0 0 0 87px',
	     		},{
//	     			columnWidth : 25,
	     			xtype : 'checkbox',
	     			fieldLabel : "Don't Bill FUTA CR",
	     			labelWidth : 120,
	     			name:'dontbillFUTACR',
//	     			width:'38%',
	     			padding : '0 0 0 10px',
	     		},{
//	     			columnWidth : 25,
	     			xtype : 'textfield',
	     			fieldLabel : 'Credit Limit',
	     			labelWidth : 110,
	     			name:'creditLimit',
	     			width:'20%',
	     			padding : '0 0 0 3px',
	     		}
	     		]

	     	},
	     	/*14th row end*/
	     	
	     	/*15th row*/
	     	{
	     		xtype : 'container',
	     		padding : '5 0 0 0',
	     		layout : {
	     			type : 'hbox',
	     		},

	     		items : [ {
//	     			columnWidth : .15,
	     			name : 'externalClientID',
	     			xtype : 'textfield',
	     			width : '20%',
	     			labelWidth : 130,
//	     			hideTrigger:true,
	     			fieldLabel : 'External Client Id',
	     		//                      allowBlank: false
	     		}, 
	     		{
//	     			columnWidth : .15,
	     			name : 'externalClientIDLen',
	     			xtype : 'textfield',
	     			width : '12%',
//	     			hideTrigger:true,
	     			labelWidth : 130,
	     			padding : '0 0 0 20px',
	     			fieldLabel : 'External Client Id Len',
	     		//                      allowBlank: false
	     		}, 
	     		{
//	     			columnWidth : 25,
	     			xtype : 'checkbox',
	     			fieldLabel : 'Allow Employee Punches',
	     			labelWidth : 130,
	     			name:'allowemployeepunches',
//	     			width:'38%',
	     			padding : '0 0 0 87px',
	     		},
	     		{
//	     			columnWidth : 25,
	     			xtype : 'checkbox',
	     			fieldLabel : "Force No Fringe Calc",
	     			labelWidth : 130,
	     			name:'forcenofringecalc',
//	     			width:'38%',
	     			padding : '0 0 0 10px',
	     		},
	     		{
//	     			columnWidth : 25,
	     			xtype : 'checkbox',
	     			fieldLabel : 'Wage Base Per Client',
	     			labelWidth : 130,
	     			name:'wagebaseperclient',
//	     			width:'20%',
	     			padding : '0 0 0 3px',
	     		}
	     		]

	     	}
	     	/*15th row end*/
	     	]
});