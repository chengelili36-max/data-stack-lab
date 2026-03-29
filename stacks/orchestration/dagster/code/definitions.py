from pathlib import Path

from dagster import Definitions, AssetExecutionContext
from dagster_dbt import DbtCliResource, dbt_assets, DbtProject

DBT_PROJECT_DIR = Path("/opt/dagster/dbt")
DBT_PROFILES_DIR = Path("/opt/dagster/dbt-profiles")

dbt_project = DbtProject(project_dir=DBT_PROJECT_DIR, profiles_dir=DBT_PROFILES_DIR)

# Parse dbt project to generate manifest.json
dbt_project.prepare_if_dev()


@dbt_assets(manifest=dbt_project.manifest_path)
def datastack_dbt_assets(context: AssetExecutionContext, dbt: DbtCliResource):
    yield from dbt.cli(["build"], context=context).stream()


defs = Definitions(
    assets=[datastack_dbt_assets],
    resources={
        "dbt": DbtCliResource(
            project_dir=dbt_project,
            profiles_dir=DBT_PROFILES_DIR,
        ),
    },
)
