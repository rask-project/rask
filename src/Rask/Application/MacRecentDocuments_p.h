#pragma once

#include <QStringList>

// NSDocumentController's recent documents (MacRecentDocuments.mm).
namespace rask::macrecent
{

// The system's list as `paths`, most recent first.
void replace(const QStringList &paths);
void clear();

} // namespace rask::macrecent
