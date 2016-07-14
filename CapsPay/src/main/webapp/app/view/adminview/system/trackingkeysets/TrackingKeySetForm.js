/**
 * This is trackingkeyset form
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.trackingkeysets.TrackingKeySetForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm','CapsPay.view.common.CustomCombo'],
	xtype:'system-trackingkeysetform',
	isDuplicateBtn:false,
	autoScroll:true,
	bodyPadding : '5 10 5 10',
	defaults:{
		xtype:'customtextfield',
		layout:'anchor'
//		labelWidth:150
	},
	fieldDefaults: {
        anchor:'100%',
        labelSeparator : '',
        labelAlign : 'top'
    },
	items:[{
		xtype : 'container',
//		padding : '0 0 0 5',
		layout : 'hbox',
		items : [
		/*hidden field value is used to save the form*/
		{
			xtype : 'customtextfield',
			fieldLabel : 'TrackingKeySetId',
			name : 'trackingKeySetId',
			hidden:true,
			width : '50%'
		},
		{
			xtype : 'customtextfield',
			fieldLabel : 'UpdateCount',
			hidden : true,
			name : 'updateCount'
		},
		/*end*/
		{
			vtype : 'spaceNotAllowed',
			xtype : 'customtextfield',
			fieldLabel : 'Set Name',
			name : 'setName',
			maxLength : 45,
			maxWidth : 300,
			width : '100%',
			allowBlank:false
		}
		         ]
	},
	{
		xtype : 'container',
		margin : '10 0 0 0',
		layout : 'hbox',
		items : [{
			xtype : 'label',
			margin : '0 0 5 0',
			text : 'Tracking Key Name'
		},{
			xtype : 'label',
			margin : '0 0 0 42',
			text : 'Allowed'
		},{
			xtype : 'label',
			margin : '0 0 0 31',
			text : 'Required'
		}]
	},
	{
		xtype : 'container',
		margin : '5 0 0 0',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			name : 'tk1Name',
			maxWidth : 120,
			maxLength : 15
		},
		{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk1Allow',
			reference:'cbTk1Allow',
			margin : '0 0 0 45'
		},{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk1Req',
			margin : '0 0 0 75',
			bind:{
				disabled:'{!cbTk1Allow.checked}'
			}
		}]
	},
	{
		xtype : 'container',
		margin : '5 0 0 0',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			name : 'tk2Name',
			maxWidth : 120,
			maxLength : 15
		},
		{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk2Allow',
			reference:'cbTk2Allow',
			margin : '0 0 0 45'
		},{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk2Req',
			margin : '0 0 0 75',
			bind:{
				disabled:'{!cbTk2Allow.checked}'
			}
		}]
	},
	{
		xtype : 'container',
		margin : '5 0 0 0',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			name : 'tk3Name',
			maxWidth : 120,
			maxLength : 15
		},
		{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk3Allow',
			reference:'cbTk3Allow',
			margin : '0 0 0 45'
		},{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk3Req',
			margin : '0 0 0 75',
			bind:{
				disabled:'{!cbTk3Allow.checked}'
			}
		}]
	},
	{
		xtype : 'container',
		margin : '5 0 0 0',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			name : 'tk2Name',
			maxWidth : 120,
			maxLength : 15
		},
		{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk4Allow',
			reference:'cbTk4Allow',
			margin : '0 0 0 45'
		},{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk4Req',
			margin : '0 0 0 75',
			bind:{
				disabled:'{!cbTk4Allow.checked}'
			}
		}]
	},
	{
		xtype : 'container',
		margin : '5 0 0 0',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			name : 'tk5Name',
			maxWidth : 120,
			maxLength : 15
		},
		{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk5Allow',
			reference:'cbTk5Allow',
			margin : '0 0 0 45'
		},{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk5Req',
			margin : '0 0 0 75',
			bind:{
				disabled:'{!cbTk5Allow.checked}'
			}
		}]
	},
	{
		xtype : 'container',
		margin : '5 0 0 0',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			name : 'tk6Name',
			maxWidth : 120,
			maxLength : 15
		},
		{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk6Allow',
			reference:'cbTk6Allow',
			margin : '0 0 0 45'
		},{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk6Req',
			margin : '0 0 0 75',
			bind:{
				disabled:'{!cbTk6Allow.checked}'
			}
		}]
	},
	{
		xtype : 'container',
		margin : '5 0 0 0',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			name : 'tk7Name',
			maxWidth : 120,
			maxLength : 15
		},
		{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk7Allow',
			reference:'cbTk7Allow',
			margin : '0 0 0 45'
		},{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk7Req',
			margin : '0 0 0 75',
			bind:{
				disabled:'{!cbTk7Allow.checked}'
			}
		}]
	},
	{
		xtype : 'container',
		margin : '5 0 0 0',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			name : 'tk8Name',
			maxWidth : 120,
			maxLength : 15
		},
		{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk8Allow',
			reference:'cbTk8Allow',
			margin : '0 0 0 45'
		},{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk8Req',
			margin : '0 0 0 75',
			bind:{
				disabled:'{!cbTk8Allow.checked}'
			}
		}]
	},
	{
		xtype : 'container',
		margin : '5 0 0 0',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			name : 'tk9Name',
			maxWidth : 120,
			maxLength : 15
		},
		{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk9Allow',
			reference:'cbTk9Allow',
			margin : '0 0 0 45'
		},{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk9Req',
			margin : '0 0 0 75',
			bind:{
				disabled:'{!cbTk9Allow.checked}'
			}
		}]
	},
	{
		xtype : 'container',
		margin : '5 0 0 0',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			name : 'tk10Name',
			maxWidth : 120,
			maxLength : 15
		},
		{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk10Allow',
			reference:'cbTk10Allow',
			margin : '0 0 0 45'
		},{
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			maxWidth : 110,
			name : 'tk10Req',
			margin : '0 0 0 75',
			bind:{
				disabled:'{!cbTk10Allow.checked}'
			}
		}]
	},
	
	/*{
		xtype : 'container',
		margin : '10 0 0 0',
		layout : 'hbox',
		items : [{
			columnWidth : .11,
			xtype : 'container',
			maxWidth : 120,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			defaults : {
				maxWidth : 120,
				xtype : 'customtextfield'
			},
			items : [ {
				xtype : 'label',
				margin : '0 0 5 0',
				text : 'Tracking Key Name'
			}, {
				name : 'tk1Name',
				maxLength : 15
			}, {
				name : 'tk2Name',
				maxLength : 15
			}, {
				name : 'tk3Name',
				maxLength : 15
			}, {
				name : 'tk4Name',
				maxLength : 15
			}, {
				name : 'tk5Name',
				maxLength : 15
			}, {
				name : 'tk6Name',
				maxLength : 15
			}, {
				name : 'tk7Name',
				maxLength : 15
			}, {
				name : 'tk8Name',
				maxLength : 15
			}, {
				name : 'tk9Name',
				maxLength : 15
			}, {
				name : 'tk10Name',
				maxLength : 15
			}]
		}, 
		{
			columnWidth : .11,
			xtype : 'container',
			margin : '0 0 0 30',
			maxWidth : 110,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			defaults : {
				maxWidth : 110,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [ {
				xtype : 'label',
				margin : '0 0 5 0',
				text : 'Allowed'
			}, {
				name : 'tk1Allow',
				reference:'cbTk1Allow',
				margin : '0 0 0 15'
			}, {
				name : 'tk2Allow',
				reference:'cbTk2Allow',
				margin : '5 0 0 15'
			},{
				name : 'tk3Allow',
				reference:'cbTk3Allow',
				margin : '5 0 0 15'
			},{
				name : 'tk4Allow',
				reference:'cbTk4Allow',
				margin : '5 0 0 15'
			},{
				name : 'tk5Allow',
				reference:'cbTk5Allow',
				margin : '5 0 0 15'
			},{
				name : 'tk6Allow',
				reference:'cbTk6Allow',
				margin : '5 0 0 15'
			},{
				name : 'tk7Allow',
				reference:'cbTk7Allow',
				margin : '5 0 0 15'
			},{
				name : 'tk8Allow',
				reference:'cbTk8Allow',
				margin : '5 0 0 15'
			},{
				name : 'tk9Allow',
				reference:'cbTk9Allow',
				margin : '5 0 0 15'
			},{
				name : 'tk10Allow',
				reference:'cbTk10Allow',
				margin : '5 0 0 15'
			}]
		},
		{
			columnWidth : .11,
			xtype : 'container',
			margin : '0 0 0 30',
			maxWidth : 110,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			defaults : {
				maxWidth : 110,
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [ {
				xtype : 'label',
				margin : '0 0 5 0',
				text : 'Required'
			}, {
				name : 'tk1Req',
				margin : '0 0 0 15',
				bind:{
					disabled:'{!cbTk1Allow.checked}'
				}
			}, {
				name : 'tk2Req',
				margin : '5 0 0 15',
				bind:{
					disabled:'{!cbTk2Allow.checked}'
				}
			},{
				name : 'tk3Req',
				margin : '5 0 0 15',
				bind:{
					disabled:'{!cbTk3Allow.checked}'
				}
			},{
				name : 'tk4Req',
				margin : '5 0 0 15',
				bind:{
					disabled:'{!cbTk4Allow.checked}'
				}
			},{
				name : 'tk5Req',
				margin : '5 0 0 15',
				bind:{
					disabled:'{!cbTk5Allow.checked}'
				}
			},{
				name : 'tk6Req',
				margin : '5 0 0 15',
				bind:{
					disabled:'{!cbTk6Allow.checked}'
				}
			},{
				name : 'tk7Req',
				margin : '5 0 0 15',
				bind:{
					disabled:'{!cbTk7Allow.checked}'
				}
			},{
				name : 'tk8Req',
				margin : '5 0 0 15',
				bind:{
					disabled:'{!cbTk8Allow.checked}'
				}
			},{
				name : 'tk9Req',
				margin : '5 0 0 15',
				bind:{
					disabled:'{!cbTk9Allow.checked}'
				}
			},{
				name : 'tk10Req',
				margin : '5 0 0 15',
				bind:{
					disabled:'{!cbTk10Allow.checked}'
				}
			}]
		}
		]
	},*/

		 {
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [ {
				xtype : 'displayfield',
				labelWidth : 140,
				maxWidth : 120,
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
//		]
//	} 
	]
});