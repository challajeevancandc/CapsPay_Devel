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
	bodyPadding:10,
	defaults:{
		xtype:'customtextfield',
		layout:'anchor'
//		labelWidth:150
	},
	fieldDefaults: {
        msgTarget: 'side',
        anchor:'100%',
        labelAlign : 'top'
//        labelStyle: 'font-weight:bold'
    },
	items:[{
		xtype : 'container',
		anchor : '80%',
//		padding : '0 0 0 5',
		layout : 'hbox',
		items : [
		/*hidden field value is used to save the form*/
		{
			xtype : 'customtextfield',
			fieldLabel : 'idtrackingKeySet',
			name : 'id',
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
			xtype : 'customtextfield',
			fieldLabel : 'Set Name',
			name : 'setName',
			maxLength : 45,
			width : '50%',
			allowBlank:false
		}
		         ]
	},
	{
		xtype : 'container',
		anchor : '80%',
		padding : '25 25 0 0',
		layout : 'vbox',
		items : [
		/* column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			items : [ 
			{
				xtype:'label',
				text : 'Tracking Key Name'
//				anchor : '95%',
			},
			{
				xtype:'label',
				text : 'Allowed',
				margin:'0 0 0 80px'
			},
			{
				xtype:'label',
				text : 'Required',
				margin:'0 0 0 15px'
			}
			]
		},
		/*column ends */
		/* first column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			defaults : {				
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [  {
				xtype : 'customtextfield',
				name : 'tk1Name',
				maxLength : 15,
				anchor : '10%'
			},
			{
				name : 'tk1Allow',
				reference:'tk1Allow',
				margin:'0 0 0 35px'
			},
			{
				name : 'tk1Req',
				bind:{
					disabled:'{!tk1Allow.checked}'
				},
				margin:'0 0 0 30px'
			}
			]
		},
		/* first column ends */
		/* second column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [  {
				xtype : 'customtextfield',
				name : 'tk2Name',
				maxLength : 15,
				anchor : '15%'
			},
			{
				name : 'tk2Allow',
				reference:'tk2Allow',
				margin:'0 0 0 35px'
			},
			{
				name : 'tk2Req',
				bind:{
					disabled:'{!tk2Allow.checked}'
				},
				margin:'0 0 0 30px'
			}
			]
		},
		/* second column ends */
		/* 3rd column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [  {
				xtype : 'customtextfield',
				name : 'tk3Name',
				maxLength : 15,
				anchor : '10%'
			},
			{
				name : 'tk3Allow',
				reference:'tk3Allow',
				margin:'0 0 0 35px'
			},
			{
				name : 'tk3Req',
				bind:{
					disabled:'{!tk3Allow.checked}'
				},
				margin:'0 0 0 30px'
			}
			]
		},
		/* 3rd column ends */
		/* 4th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [  {
				xtype : 'customtextfield',
				name : 'tk4Name',
				maxLength : 15,
				anchor : '10%'
			},
			{
				name : 'tk4Allow',
				reference:'tk4Allow',
				margin:'0 0 0 35px'
			},
			{
				name : 'tk4Req',
				bind:{
					disabled:'{!tk4Allow.checked}'
				},
				margin:'0 0 0 30px'
			}
			]
		},
		/* 4th column ends */
		/* 5th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [  {
				xtype : 'customtextfield',
				name : 'tk5Name',
				maxLength : 15,
				anchor : '10%'
			},
			{
				name : 'tk5Allow',
				reference:'tk5Allow',
				margin:'0 0 0 35px'
			},
			{
				name : 'tk5Req',
				bind:{
					disabled:'{!tk5Allow.checked}'
				},
				margin:'0 0 0 30px'
			}
			]
		},
		/* 5th column ends */
		/* 6st column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [  {
				xtype : 'customtextfield',
				name : 'tk6Name',
				maxLength : 15,
				anchor : '10%'
			},
			{
				name : 'tk6Allow',
				reference:'tk6Allow',
				margin:'0 0 0 35px'
			},
			{
				name : 'tk6Req',
				bind:{
					disabled:'{!tk6Allow.checked}'
				},
				margin:'0 0 0 30px'
			}
			]
		},
		/* 6st column ends */
		/* 7th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [  {
				xtype : 'customtextfield',
				name : 'tk7Name',
				maxLength : 15,
				anchor : '10%'
			},
			{
				name : 'tk7Allow',
				reference:'tk7Allow',
				margin:'0 0 0 35px'
			},
			{
				name : 'tk7Req',
				bind:{
					disabled:'{!tk7Allow.checked}'
				},
				margin:'0 0 0 30px'
			}
			]
		},
		/* third column ends */
		/* 8th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [  {
				xtype : 'customtextfield',
				name : 'tk8Name',
				maxLength : 15,
				anchor : '10%'
			},
			{
				name : 'tk8Allow',
				reference:'tk8Allow',
				margin:'0 0 0 35px'
			},
			{
				name : 'tk8Req',
				bind:{
					disabled:'{!tk8Allow.checked}'
				},
				margin:'0 0 0 30px'
			}
			]
		},
		/* 8th column ends */
		/* 9th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [  {
				xtype : 'customtextfield',
				name : 'tk9Name',
				maxLength : 15,
				anchor : '10%'
			},
			{
				name : 'tk9Allow',
				reference:'tk9Allow',
				margin:'0 0 0 35px'
			},
			{
				name : 'tk9Req',
				bind:{
					disabled:'{!tk9Allow.checked}'
				},
				margin:'0 0 0 30px'
			}
			]
		},
		/* 9th column ends */
		/* 10th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			defaults : {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [  {
				xtype : 'customtextfield',
				name : 'tk10Name',
				maxLength : 15,
				anchor : '10%'
			},
			{
				name : 'tk10Allow',
				reference:'tk10Allow',
				margin:'0 0 0 35px'
			},
			{
				name : 'tk10Req',
				bind:{
					disabled:'{!tk10Allow.checked}'
				},
				margin:'0 0 0 30px'
			}
			]
		},
		/* 10th column ends */
		
		{
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
//			anchor : '80%',
			items : [ {
				xtype : 'displayfield',
				fieldLabel : 'Last updated By'
			},
			{
				xtype : 'tbspacer',
				width : 5
			}, 
			{
				xtype : 'displayfield',
				name : 'updateUser'
			},
			{
				xtype : 'tbspacer',
				width : 50
			}, 
			{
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
		}
		]
	} 
	]
});