# Antes dos nós: a AWS calcula o limite de pods na criação do node group, com o vpc-cni do momento.
resource "aws_eks_addon" "before_compute" {
  for_each = { for name, addon in var.cluster_addons : name => addon if addon.before_compute }

  cluster_name = aws_eks_cluster.main.name
  addon_name   = each.key

  addon_version               = each.value.version
  service_account_role_arn    = each.value.service_account_role_arn
  configuration_values        = each.value.configuration_values
  preserve                    = each.value.preserve
  resolve_conflicts_on_create = each.value.resolve_conflicts_on_create
  resolve_conflicts_on_update = each.value.resolve_conflicts_on_update

  tags = var.tags
}

resource "aws_eks_addon" "managed" {
  for_each = { for name, addon in var.cluster_addons : name => addon if !addon.before_compute }

  cluster_name = aws_eks_cluster.main.name
  addon_name   = each.key

  addon_version               = each.value.version
  service_account_role_arn    = each.value.service_account_role_arn
  configuration_values        = each.value.configuration_values
  preserve                    = each.value.preserve
  resolve_conflicts_on_create = each.value.resolve_conflicts_on_create
  resolve_conflicts_on_update = each.value.resolve_conflicts_on_update

  tags = var.tags

  depends_on = [aws_eks_node_group.managed]
}
