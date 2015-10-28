/**
 * Client - Client Expense Cost Code form view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientexpensecostcodes.ClientExpenseCostCodeForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'mainclient-clientexpensecostcodeform',
			bodyPadding : '5 10 5 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 100,
				anchor : '100%'
//				maxWidth : 700
			},
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'HgRVRuleAssignmentId',
				hidden : true,
				name : 'hgRvRuleAssignmentId'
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
					store : '{unionLocalListBasedUponContract}'
				},
				
				maxWidth : 250,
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
					store : '{scheduleListBasedUponUnion}'
				},
				maxWidth : 250,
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
					store : '{occCodeListBasedUponSchedule}'
				},
				maxWidth : 250,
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
					store : '{budgetList}'
				},
				maxWidth : 250,
				valueField : 'budget',
				displayField : 'budget',
				queryMode : 'local',
				name : 'budget'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Hiring Location',
				bind : {
					store : '{hiringLocationList}'
				},
				maxWidth : 350,
				valueField : 'UnionJurisdictionId',
				displayField : 'name',
				queryMode : 'local',
				name : 'unionJurisdictionId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Work Zone',
				bind : {
					store : '{workZoneList}'
				},
				maxWidth : 350,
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
				maxWidth : 200,
				valueField : 'prod',
				displayField : 'prod',
				queryMode : 'local',
				name : 'prod'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Expense',
				bind : {
					store : '{expenseList}'
				},
				maxWidth : 250,
				allowBlank : false,
				forceSelection : true,
				valueField : 'expenseCode',
				displayField : 'expenseName',
				queryMode : 'local',
				name : 'expenseCode'
			}, 
			{
				xtype : 'fieldcontainer',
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
			}  ]

		});