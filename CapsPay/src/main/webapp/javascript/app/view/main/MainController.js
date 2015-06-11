/**
 * This class is the main view for the application. It is specified in app.js as the
 * "autoCreateViewport" property. That setting automatically applies the "viewport"
 * plugin to promote that instance of this class to the body element.
 *
 * TODO - Replace this content of this view to suite the needs of your application.
 */
Ext.define('CapsPay.view.main.MainController', {
    extend: 'Ext.app.ViewController',
    requires:['CapsPay.view.routing.Routes'],
    mixins: ['CapsPay.view.routing.Routes'],
    alias: 'controller.main',
    routes:{
    	'!:tab':'processRoutes'
    },
    onClickButton: function () {
//        Ext.Msg.confirm('Confirm', 'Are you sure?', 'onConfirm', this);
    	
    	// Remove the localStorage key/value
    	sessionStorage.removeItem('CapsPayLoggedIn');

        // Remove Main View
        this.getView().destroy();

        // Add the Login Window
        Ext.widget('login');
    },

//    onConfirm: function (choice) {
//        if (choice === 'yes') {
//            //
//        }
//    }
});
