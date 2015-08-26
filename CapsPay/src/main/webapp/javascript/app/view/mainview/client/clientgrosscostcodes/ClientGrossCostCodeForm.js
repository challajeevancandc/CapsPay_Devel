/**
 * Client - Client Gross Cost Code form view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientgrosscostcodes.ClientGrossCostCodeForm',
		{
			extend : 'CapsPay.view.common.CustomForm',
			requires : [ 'CapsPay.view.common.CustomForm' ],
			xtype : 'mainclient-clientgrosscostcodeform',
			bodyPadding : '20 10 20 10',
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
				fieldLabel : 'IdClientCostCodeMapping',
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
				selectOnFocus : true,
				fieldLabel : 'Htg Pay Code',
				bind : {
					store : '{htgPayCodeList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'htgPayCode',
				displayField : 'htgPayName',
				queryMode : 'local',
				name : 'htgPayCode'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Multiplier',
				maxLength : 5,
				allowBlank : false,
				maxWidth : 250,
				name : 'mult'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Day Number',
				bind : {
					store : '{dayNumberList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'id',
				displayField : 'dayNumber',
				queryMode : 'local',
				name : 'dayNumber'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Day of Week',
				bind : {
					store : '{dayOfWeekList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				valueField : 'dayOfWeek',
				displayField : 'dayOfWeek',
				queryMode : 'local',
				name : 'dayOfWeek'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Contract Name',
				bind : {
					store : '{contractList}'
				},
				listConfig : {
					minWidth : 300
				},
				maxWidth : 400,
				allowBlank : false,
				forceSelection : true,
				valueField : 'id',
				displayField : 'contractName',
				queryMode : 'local',
				name : 'contractName'
			}, {
				xtype : 'combo',
				selectOnFocus : true,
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
				selectOnFocus : true,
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
				selectOnFocus : true,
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