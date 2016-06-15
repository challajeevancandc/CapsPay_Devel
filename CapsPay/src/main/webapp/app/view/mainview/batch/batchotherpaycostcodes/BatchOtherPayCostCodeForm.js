/**
 * Batch - Batch Other Pay Cost Code form view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchotherpaycostcodes.BatchOtherPayCostCodeForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'batch-batchotherpaycostcodeform',
			bodyPadding : '5 10 5 10',
			autoScroll : true,
			layout : {
				type : 'anchor',
				align : 'stretch',
				pack : 'start'
			},
			defaults : {
				labelWidth : 120,
				anchor : '100%'
//				maxWidth : 700
			},
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'customtextfield',
				fieldLabel : 'batchOtherPayCostCodeId',
				hidden : true,
				name : 'batchOtherPayCostCodeId'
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
					store : '{contractUnionComboListByContractId}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'contractUnionId',
				displayField : 'unionId',
				queryMode : 'local',
				name : 'contractUnionId',
				reference : 'contractUnoinLocalCmb',
				listeners : {
					select : 'onContractUnionLocalSelect'
				}
			}, 
			
			{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Schedule',
				bind : {
					store : '{contractUnionScheduleComboListByUnionId}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				/*allowBlank : false,*/
				//forceSelection : true,
				valueField : 'contractUnionScheduleId',
				displayField : 'scheduleCode',
				queryMode : 'local',
				name : 'contractUnionScheduleId',
				reference : 'contractUnoinScheduleCmb',
				listeners : {
					select : 'onContractUnionLocalScheduleSelect'
				}
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Occ Code',
				bind : {
					store : '{contractUnionScheduleOccupationComboListByScheduleId}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				/*allowBlank : false,*/
				//forceSelection : true,
				valueField : 'contractUnionScheduleOccupationId',
				displayField : 'occupationCode',
				tpl: Ext.create('Ext.XTemplate',
		                  '<tpl for=".">',
		                   '<div class="x-boundlist-item">',
		                     '{occupationCode} - {description}',
		                   '</div>',
		                  '</tpl>'
				),
				queryMode : 'local',
				reference : 'contractUnoinScheduleOccupationCmb',
				name : 'contractUnionScheduleOccupationId'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Budget',
				bind : {
					store : '{budgetList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				valueField : 'lookupId',
				displayField : 'value',
				queryMode : 'local',
				name : 'budgetTypeId',
				reference : 'budgetCmb'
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
				valueField : 'hireLocationId',
				displayField : 'hireLocationName',
				queryMode : 'local',
				name : 'hireLocationId'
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
				reference : 'workZoneCmb',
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
				fieldLabel : 'OtherPay',
				bind : {
					store : '{otherPayComboList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'otherPayDefinitionId',
				displayField : 'otherPayCode',
				queryMode : 'local',
				reference : 'otherPayDefinitionCmb',
				name : 'otherPayDefinitionId'
			}, 
			{
				xtype : 'fieldcontainer',
				reference : 'trackingKeysFieldSet',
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
					reference : 'tk1Name',
					allowBlank : false,
					maxWidth : 150,
					maxLength : 20,
					name : 'tk1Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk2 Val',
					reference : 'tk2Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk2Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk3 Val',
					reference : 'tk3Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk3Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk4 Val',
					reference : 'tk4Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk4Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk5 Val',
					reference : 'tk5Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk5Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk6 Val',
					reference : 'tk6Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk6Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk7 Val',
					reference : 'tk7Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk7Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk8 Val',
					reference : 'tk8Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk8Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk9 Val',
					reference : 'tk9Name',
					maxWidth : 150,
					maxLength : 20,
					margin : '0 0 0 5',
					name : 'tk9Value'
				},{
					xtype : 'customtextfield',
					fieldLabel : 'Tk10 Val',
					reference : 'tk10Name',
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
				} ]
			}
 ]

		});