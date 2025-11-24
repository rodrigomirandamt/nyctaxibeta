{% docs market_share_calculation %}

### Cálculo de Market Share

O cálculo de participação de mercado (Market Share) é realizado dividindo o volume do fornecedor pelo total do mês.

**Fórmula:**
$$
Market Share = \frac{\text{Volume do Vendor}}{\text{Volume Total do Mês}}
$$

**Regras de Negócio:**
- O volume total é calculado agrupando por `ano` e `mês`.
- Valores nulos em `vendor_id` são excluídos do cálculo principal, mas incluídos no totalizador.
- O resultado é apresentado em decimal (ex: 0.45 = 45%).

**Sinais de Alerta:**
- Se a soma do market share de todos os vendors for > 1.0, há duplicação de dados.
- Se for < 0.99, verifique se há vendors desconhecidos não mapeados.

{% enddocs %}

