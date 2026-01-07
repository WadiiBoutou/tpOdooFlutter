# from odoo import http


# class SimpleInventory(http.Controller):
#     @http.route('/simple_inventory/simple_inventory', auth='public')
#     def index(self, **kw):
#         return "Hello, world"

#     @http.route('/simple_inventory/simple_inventory/objects', auth='public')
#     def list(self, **kw):
#         return http.request.render('simple_inventory.listing', {
#             'root': '/simple_inventory/simple_inventory',
#             'objects': http.request.env['simple_inventory.simple_inventory'].search([]),
#         })

#     @http.route('/simple_inventory/simple_inventory/objects/<model("simple_inventory.simple_inventory"):obj>', auth='public')
#     def object(self, obj, **kw):
#         return http.request.render('simple_inventory.object', {
#             'object': obj
#         })

