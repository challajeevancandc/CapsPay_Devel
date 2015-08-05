/**
 * Client - Client Other Pay Cost Code form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientotherpaycostcodes.ClientOtherPayCostCodeForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'client-clientotherpaycostcodeform',
			bodyPadding : '20 10 20 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 120,
				anchor : '100%',
				maxWidth : 700
			},
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'IdOtherPayAssignment',
				hidden : true,
				name : 'id'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount'
			},
			/* eof the hidden field */
			{
				xtype : 'combo',
				fieldLabel : 'Union Local',
				bind : {
					store : '{unionLocalListBasedUponContract}'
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
				fieldLabel : 'Schedule',
				bind : {
					store : '{scheduleListBasedUponUnion}'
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
				fieldLabel : 'Occ Code',
				bind : {
					store : '{occCodeListBasedUponSchedule}'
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
				name : 'occCode'
			}, {
				xtype : 'combo',
				fieldLabel : 'Budget',
				bind : {
					store : '{budgetList}'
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
				fieldLabel : 'Hiring Location',
				bind : {
					store : '{hiringLocationList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				valueField : 'idUnionJurisdiction',
				displayField : 'name',
				queryMode : 'local',
				name : 'idUnionJurisdiction'
			}, {
				xtype : 'combo',
				fieldLabel : 'Work Zone',
				bind : {
					store : '{workZoneList}'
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
				fieldLabel : 'Prod',
				bind : {
					store : '{prodList}'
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
				fieldLabel : 'Other Pay',
				bind : {
					store : '{otherPayList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'otherPayCode',
				displayField : 'otherPayName',
				queryMode : 'local',
				name : 'otherPayCode'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'AICP #',
				maxWidth : 250,
				maxLength : 20,
				decimalPrecision : 2,
				minValue : 0,
				allowBlank : false,
				name : 'aicpNumber'
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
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