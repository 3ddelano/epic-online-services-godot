import re

SINGULAR_ENDINGS = (("sses", "ss"), ("xes", "x"), ("ches", "ch"), ("shes", "sh"), ("ies", "y"))
UNCOUNTABLE_ENDINGS = ("ss", "us", "is", "Data", "data", "Info", "info")


def snake(name):
    name = re.sub(r"^b(?=[A-Z])", "", name)
    name = re.sub(r"(?<=[A-Z]{2})s(?=[A-Z]|$)", "S", name)
    name = re.sub(r"([A-Z]+)([A-Z][a-z])", r"\1_\2", name)
    name = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", name)
    return name.lower()


def singular(name):
    for ending, replacement in SINGULAR_ENDINGS:
        if name.endswith(ending):
            return name[:-len(ending)] + replacement
    if name.endswith(UNCOUNTABLE_ENDINGS):
        return name
    return name[:-1] if name.endswith("s") else name


def plural(name):
    return name if name.endswith("s") else name + "s"


def lower_first(name):
    return name[:1].lower() + name[1:]
