/**
 * This is trakingkeyset form
 * @author svangara
 */

Ext.define('CapsPay.view.system.trakingkeysets.TrackingKeySetForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm','CapsPay.view.common.CustomCombo'],
	xtype:'trakingkeysetform',
	isDuplicateBtn:false,
	autoScroll:true,
	bodyPadding:10,
	defaults:{
		xtype:'customtextfield',
		layout:'anchor',
//		labelWidth:150
	},
	fieldDefaults: {
        msgTarget: 'side',
        anchor:'100%',
        labelAlign : 'top',
//        labelStyle: 'font-weight:bold'
    },
	items:[{
		xtype : 'container',
		anchor : '80%',
//		padding : '0 0 0 5',
		layout : 'hbox',
		items : [
		{
			xtype : 'customtextfield',
			fieldLabel : 'Set Name',
			name : 'SetName',
			width : '50%',
		},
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
				text : 'Tracking Key Name',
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
			},
			]
		},
		/*column ends */
		/* first column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [  {
				xtype : 'customtextfield',
				name : 'Tk1Name',
				anchor : '10%',
			},
			{
				xtype : 'checkbox',
				name : 'Tk1Allow',
				margin:'0 0 0 35px'
			},
			{
				xtype : 'checkbox',
				name : 'Tk1Req',
				margin:'0 0 0 30px'
			},
			]
		},
		/* first column ends */
		/* second column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [  {
				xtype : 'customtextfield',
				name : 'Tk2Name',
				anchor : '15%',
			},
			{
				xtype : 'checkbox',
				name : 'Tk2Allow',
				margin:'0 0 0 35px'
			},
			{
				xtype : 'checkbox',
				name : 'Tk2Req',
				margin:'0 0 0 30px'
			},
			]
		},
		/* second column ends */
		/* 3rd column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [  {
				xtype : 'customtextfield',
				name : 'Tk3Name',
				anchor : '10%',
			},
			{
				xtype : 'checkbox',
				name : 'Tk3Allow',
				margin:'0 0 0 35px'
			},
			{
				xtype : 'checkbox',
				name : 'Tk3Req',
				margin:'0 0 0 30px'
			},
			]
		},
		/* 3rd column ends */
		/* 4th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [  {
				xtype : 'customtextfield',
				name : 'Tk4Name',
				anchor : '10%',
			},
			{
				xtype : 'checkbox',
				name : 'Tk4Allow',
				margin:'0 0 0 35px'
			},
			{
				xtype : 'checkbox',
				name : 'Tk4Req',
				margin:'0 0 0 30px'
			},
			]
		},
		/* 4th column ends */
		/* 5th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [  {
				xtype : 'customtextfield',
				name : 'Tk5Name',
				anchor : '10%',
			},
			{
				xtype : 'checkbox',
				name : 'Tk5Allow',
				margin:'0 0 0 35px'
			},
			{
				xtype : 'checkbox',
				name : 'Tk5Req',
				margin:'0 0 0 30px'
			},
			]
		},
		/* 5th column ends */
		/* 6st column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [  {
				xtype : 'customtextfield',
				name : 'Tk6Name',
				anchor : '10%',
			},
			{
				xtype : 'checkbox',
				name : 'Tk6Allow',
				margin:'0 0 0 35px'
			},
			{
				xtype : 'checkbox',
				name : 'Tk6Req',
				margin:'0 0 0 30px'
			},
			]
		},
		/* 6st column ends */
		/* 7th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [  {
				xtype : 'customtextfield',
				name : 'Tk7Name',
				anchor : '10%',
			},
			{
				xtype : 'checkbox',
				name : 'Tk7Allow',
				margin:'0 0 0 35px'
			},
			{
				xtype : 'checkbox',
				name : 'Tk7Req',
				margin:'0 0 0 30px'
			},
			]
		},
		/* third column ends */
		/* 8th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [  {
				xtype : 'customtextfield',
				name : 'Tk8Name',
				anchor : '10%',
			},
			{
				xtype : 'checkbox',
				name : 'Tk8Allow',
				margin:'0 0 0 35px'
			},
			{
				xtype : 'checkbox',
				name : 'Tk8Req',
				margin:'0 0 0 30px'
			},
			]
		},
		/* 8th column ends */
		/* 9th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [  {
				xtype : 'customtextfield',
				name : 'Tk9Name',
				anchor : '10%',
			},
			{
				xtype : 'checkbox',
				name : 'Tk9Allow',
				margin:'0 0 0 35px'
			},
			{
				xtype : 'checkbox',
				name : 'Tk9Req',
				margin:'0 0 0 30px'
			},
			]
		},
		/* 9th column ends */
		/* 10th column */
		{
			xtype : 'container',
//			flex : 1,
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [  {
				xtype : 'customtextfield',
				name : 'Tk10Name',
				anchor : '10%',
			},
			{
				xtype : 'checkbox',
				name : 'Tk10Allow',
				margin:'0 0 0 35px'
			},
			{
				xtype : 'checkbox',
				name : 'Tk10Req',
				margin:'0 0 0 30px'
			},
			]
		},
		/* 10th column ends */
		]
	} 
	],
});