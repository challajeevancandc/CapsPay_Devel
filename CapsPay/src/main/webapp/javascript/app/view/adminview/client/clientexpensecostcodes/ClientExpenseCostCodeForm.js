/**
 * Client - Client Expense Cost Code form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientexpensecostcodes.ClientExpenseCostCodeForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'client-clientexpensecostcodeform',
			bodyPadding : '5 10 10 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			fieldDefaults :{
				labelWidth : 120,
				anchor : '100%',
				labelSeparator : ''
			},
			defaults : {
//				maxWidth : 700
			},
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'ClientExpenseCostCodeId',
				hidden : true,
				name : 'clientExpenseCostCodeId'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount'
			},
			/* eof the hidden field */
			{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Union Local',
				bind : {
					store : '{unionLocalComboListBasedUponContract}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'unionId',
				displayField : 'unionName',
				queryMode : 'local',
				name : 'unionId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Schedule',
				bind : {
					store : '{scheduleComboListBasedUponUnion}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'scheduleId',
				displayField : 'schedule',
				queryMode : 'local',
				name : 'scheduleId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Occ Code',
				bind : {
					store : '{occupationCodeComboListBasedUponSchedule}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'occCode',
				displayField : 'occName',
				queryMode : 'local',
				name : 'occupationCode'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Budget',
				bind : {
					store : '{budgetComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				valueField : 'budget',
				displayField : 'budget',
				queryMode : 'local',
				name : 'budget'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Hiring Location',
				bind : {
					store : '{hiringLocationComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				valueField : 'UnionJurisdictionId',
				displayField : 'name',
				queryMode : 'local',
				name : 'unionJurisdictionId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Work Zone',
				bind : {
					store : '{workZoneComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				valueField : 'workZone',
				displayField : 'workZone',
				queryMode : 'local',
				name : 'workZone'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Prod',
				bind : {
					store : '{prodComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 250,
				valueField : 'prod',
				displayField : 'prod',
				queryMode : 'local',
				name : 'prod'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Expense',
				bind : {
					store : '{expenseComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'expenseCode',
				displayField : 'expenseName',
				queryMode : 'local',
				name : 'expenseCode'
			}, 
			{
				xtype : 'container',
				layout :{
					type:'hbox',
					align : 'stretch',
					pack:'start'
				},
				anchor : '100%',
//				padding : '5 5 0 0',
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
					name : 'tk1Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk2 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk2Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk3 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk3Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk4 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk4Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk5 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk5Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk6 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk6Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk7 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk7Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk8 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk8Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk9 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk9Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk10 Val',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk10Value'
				}  ]
			},
			{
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