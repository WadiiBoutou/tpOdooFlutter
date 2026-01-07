# Fichier: simple_inventory/models/stock.py
from odoo import models, fields, api
from odoo.exceptions import ValidationError

class SimpleProduct(models.Model):
    _name = 'simple.product'
    _description = 'Produit'

    name = fields.Char(string='Nom du Produit', required=True)
    description = fields.Text(string='Description')
    
    # Gestion du stock et alertes 
    quantity = fields.Float(string='Quantité en Stock', default=0.0, readonly=True)
    min_quantity = fields.Float(string='Stock Minimum (Alerte)', default=5.0)
    
    # Champ calculé pour savoir si on est en alerte (Utilisé dans la vue)
    alert_triggered = fields.Boolean(string='Alerte Stock Bas', compute='_compute_alert', store=True)

    @api.depends('quantity', 'min_quantity')
    def _compute_alert(self):
        for record in self:
            # Si la quantité est inférieure au minimum défini
            record.alert_triggered = record.quantity < record.min_quantity

class StockMove(models.Model):
    _name = 'simple.stock.move'
    _description = 'Mouvement de Stock'
    _order = 'date desc'

    product_id = fields.Many2one('simple.product', string='Produit', required=True)
    date = fields.Date(string='Date', default=fields.Date.today)
    qty = fields.Float(string='Quantité', required=True)
    
    # Type de mouvement : Entrée ou Sortie 
    move_type = fields.Selection([
        ('in', 'Entrée'),
        ('out', 'Sortie')
    ], string='Type de Mouvement', required=True, default='in')

    @api.model
    def create(self, vals):
        # Automatisation : Mise à jour du stock produit lors de la création d'un mouvement 
        record = super(StockMove, self).create(vals)
        product = record.product_id
        
        if record.move_type == 'in':
            product.quantity += record.qty
        elif record.move_type == 'out':
            if product.quantity < record.qty:
                # Contrainte métier : on ne peut pas sortir plus que ce qu'on a [cite: 44]
                raise ValidationError(f"Stock insuffisant pour {product.name}. Disponible: {product.quantity}")
            product.quantity -= record.qty
            
        return record