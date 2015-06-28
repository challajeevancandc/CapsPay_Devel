/**
 * This class is the main view for the application. It is specified in app.js as the
 * "autoCreateViewport" property. That setting automatically applies the "viewport"
 * plugin to promote that instance of this class to the body element.
 *
 * TODO - Replace this content of this view to suite the needs of your application.
 *
 *
 */

Ext.define('CapsPay.view.main.Main',
		{
			extend : 'Ext.panel.Panel',
			requires : [ 'CapsPay.view.main.MainController',
					'CapsPay.view.main.MainModel',
					'CapsPay.view.header.Header',
					'CapsPay.view.header.MainHeader',
					'CapsPay.view.navigation.NavPanel' ],

			xtype : 'app-main',

			controller : 'main',
			plugins : 'viewport',
			viewModel : {
				type : 'main'
			},

			layout : {
				type : 'border'
			},
			dockedItems:[{
				xtype:'app-mainheader',
				dock:'top'
			}],

			items : [ {
				xtype : 'navpanel',
				bind : {
					title : '{name}'
				},
				region : 'west',
				width : 250,
				split : true,
				collapsible : true
			},
//			{
//				region : 'north',
//				height : 35,
//				xtype : 'panel',
//				border : false,
//				bodyStyle : 'background:transparent !important;',
//				layout : {
//					type : 'hbox',
//					align : 'stretch',
//					pack : 'start'
//				},
//				items : [ {
//					region : 'west',
//					xtype : 'image',
//					src : '../CapsPay/resources/images/logo.png',
//					width : 250,
//					cls : 'logoImg'
//				}, {
//					flex : 1,
//					region : 'center',
//					xtype : 'panel',
//					bodyStyle : 'background:transparent !important;',
//					border : false,
//					layout : {
//						type : 'vbox',
//						align : 'stretch',
//						pack : 'start'
//					},
//					items : [
//					//            	    	    {
//					//            	    	        xtype: 'app-topheader',
//					//            	    	        border:false,
//					//            	    	        flex:0.5//,
//					//            	    	        //dock: 'top'
//					//            	    	    },
//					{
//						xtype : 'app-header',
//						border : false,
//						//            	    	        flex:0.5,
//						dock : 'top'
//					} ]
//				}
//
//				]
//			},
			{
				region : 'center',
				xtype : 'tabpanel',
				reference : 'centerTabPanel',
				itemId : 'centerTabPanelItemId'
				/*,items : [ {
					xtype : 'employeedetail',
					closable : true
				} ]*/
			}

			]
		});

/*
 Ext.define('CapsPay.view.main.Main', {
 extend: 'Ext.panel.Panel',
 requires: [
 'CapsPay.view.main.MainController',
 'CapsPay.view.main.MainModel',
 'CapsPay.view.header.Header',
 'CapsPay.view.header.TopHeader',
 'CapsPay.view.navigation.NavPanel'
 ],

 xtype: 'app-main',

 controller: 'main',
 plugins: 'viewport',
 viewModel: {
 type: 'main'
 },

 layout: {
 type: 'border'
 },
 dockedItems: [{
 xtype: 'app-topheader',
 dock: 'top'
 },{
 xtype: 'app-header',
 border:false,
 dock: 'top'
 }],

 items: [
 {
 xtype:'panel',
 region:'center',
 layout: {
 type: 'border'
 },
 items:[
 {
 xtype: 'navpanel',
 bind: {
 title: '{name}'
 },
 region: 'west',
 width: 250,
 split: true,
 collapsible:true
 },
 {
 region: 'center',
 xtype: 'tabpanel',
 reference:'centerTabPanel',
 itemId:'centerTabPanelItemId',
 items:[{
 xtype:'employeedetail',
 closable:true
 }]
 }

 ]
 }
 ]
 });
 */