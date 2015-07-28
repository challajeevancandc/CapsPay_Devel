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
					'CapsPay.util.TabCloseMenu',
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
			{
				region : 'center',
				xtype : 'tabpanel',
				reference : 'centerTabPanel',
				itemId : 'centerTabPanelItemId',
				plugins:{
					ptype:'tabclosemenu'
				}
			}

			]
		});

